<!-- version: 1.0.0 -->
<!-- classification: STUDY -->
<!-- date: 2026-06-19 -->
<!-- last-updated: 2026-06-19 -->

# PLAYBOOK — apply the docs-system to any repo

A reusable kit + two scripts that install a complete documentation system into **any** project:
taxonomy + governance docs + header markers + the **PLAN** doc type + category folders +
per-folder `README` masters + a central `GLOSSARY` + per-folder `MEMORIAL` compendiums + a doc
rule wired into the project's agent file.

## What you get in the target repo

```
docs/
├── documentation/   TAXONOMY · TEMPLATES · QUICK-START · REGISTRY · GLOSSARY · README
├── features/  testing/  reviews/  changes/  PLANS/    (+ MEMORIAL.md per folder)
scripts/  docs-compile.sh · docs-append.sh · docs-bootstrap.sh · docs-migrate.sh
<AGENT_RULES>  ← the "Header markers" + "Regenerate compendium" rule appended
```

## Procedure

```bash
# 0. get the kit
git clone https://github.com/matheusmlopess/docs-system ~/docs-system

# 1. in your target repo, configure
cd <target-repo>
cp ~/docs-system/docs-system.conf.example .docs-system.conf
$EDITOR .docs-system.conf      # PROJECT_NAME, DOCS_DIR, AGENT_RULES, PLAN_BUCKET, folders

# 2. install the kit (idempotent: won't clobber an existing registry/glossary)
~/docs-system/scripts/docs-bootstrap.sh .

# 3. migrate existing docs — ALWAYS dry-run first
scripts/docs-migrate.sh --dry-run .     # review the classify → move table
scripts/docs-migrate.sh --apply .       # git mv + markers + reference sweep

# 4. build the compendiums
for d in documentation features testing reviews changes PLANS; do
  scripts/docs-compile.sh "docs/$d"
done

# 5. finish by hand
#   • reseed docs/documentation/DOCUMENTATION-REGISTRY.md (list the migrated docs)
#   • add your project terms to docs/documentation/GLOSSARY.md
#   • (optional) add doc-system entries to your repo index (project-index.yml / equivalent)

# 6. commit + PR
git add -A && git commit -m "docs: adopt docs-system (taxonomy, folders, compendiums)"
```

## Configuration (`.docs-system.conf`)

| Key | Meaning |
|---|---|
| `PROJECT_NAME` | shown in generated headings |
| `DOCS_DIR` | docs root (default `docs`) |
| `AGENT_RULES` | file the doc rule is appended to (`.ai/rules/doc-before-commit.md` \| `CLAUDE.md` \| `AGENTS.md`); created if missing |
| `PLAN_BUCKET` | dated approved-plan bucket (enables the two-bucket PLAN lifecycle); empty to disable |
| `CATEGORY_FOLDERS` | folders to scaffold |
| `KEEP_AT_ROOT` | docs that stay at the docs root (e.g. `README.md WAVE-PLAN.md`) |
| `KEEP_AS_IS` | folders left untouched by migrate (e.g. a numbered `ddd/` set) |

## How migration classifies

By filename prefix → folder: `FEATURE→features`, `TESTING→testing`,
`DESIGN/GAPS/GAP/ANALYSIS/REVIEW/INDEX/IMPLEMENTATION→reviews`, `CHANGE→changes`,
`STUDY→studies`, `ARCHITECTURE→architecture`, `PLAN→PLANS`, `SUMMARY→root`. Unknown prefixes are
listed **NEEDS-REVIEW** and never auto-moved (you classify those by hand). Dates: `<!-- date -->`
marker → git first-commit → date-in-filename → today. `git mv` preserves history.

## Verify

- `scripts/docs-compile.sh docs/<folder>` run twice → identical file (idempotent).
- `git status` shows renames (R), not delete+add.
- No stale references: `grep -rn "docs/<OLD-NAME>" --include='*.md' --include='*.yml' .` → none.
- Every moved doc has `classification` / `date` / `last-updated` markers.
- If you have a YAML index, it still parses.

## Revert

```bash
scripts/docs-compile.sh --clean docs/reviews     # remove one MEMORIAL
find docs -name MEMORIAL.md -delete              # remove all compendiums
git revert <bootstrap/migrate commits>           # everything is git-tracked
```

`MEMORIAL.md` files are purely generated — nothing depends on them; removing them changes
nothing else.

## Notes

- Re-running `docs-bootstrap.sh` is safe — it skips an existing `REGISTRY`/`GLOSSARY` and won't
  duplicate the rule.
- `docs-migrate.sh` defaults to `--dry-run`; the reference sweep is best-effort, so review the
  stale-ref grep after `--apply`.
