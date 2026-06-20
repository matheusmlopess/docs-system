<!-- version: 1.0.0 -->
<!-- classification: FEATURE -->
<!-- date: 2026-06-19 -->
<!-- last-updated: 2026-06-19 -->

# docs-system — Agent/Skill Guide

This agent packages the **docs-system** capability so any agent harness can install and maintain a
documentation system in a target repo. It exposes four scripts as **commands**.

## Capability

Install + maintain: taxonomy · category folders · header markers (`classification/date/last-updated`)
· the **PLAN** doc type · per-folder `README` indexes · a central `GLOSSARY` · date-ordered
`MEMORIAL` compendiums.

## Resources

```
agent/
├── agent-manifest.json                 # AgentFactory agent descriptor
├── skills/docs-system/
│   ├── SKILL.md                        # the skill (triggers + workflow + rule)
│   ├── skill-manifest.json
│   └── references/ PLAYBOOK.md · TAXONOMY-QUICKREF.md
├── commands/ docs-{bootstrap,migrate,compile,append}.md   # one per script
├── scripts/  docs-{bootstrap,migrate,compile,append}.sh   # the implementation
└── docs/SKILL-DOCS-SYSTEM.md           # this file
```

## Command → script map

| Command | Script | One-liner |
|---|---|---|
| `/docs-bootstrap` | `docs-bootstrap.sh` | install kit + folders + scripts + rule |
| `/docs-migrate` | `docs-migrate.sh` | classify/date/move existing docs (dry-run → apply) |
| `/docs-compile` | `docs-compile.sh` | rebuild a folder's MEMORIAL compendium |
| `/docs-append` | `docs-append.sh` | add a doc to its folder README index |

## Invocation order

`bootstrap` → `migrate --dry-run` → review → `migrate --apply` → `compile` (all folders) →
reseed registry + glossary. Thereafter: **on every doc create/edit, run `compile` on its folder.**

See `../skills/docs-system/SKILL.md` for the full skill and `references/PLAYBOOK.md` for the
procedure. Harness-specific install steps: `CONSUMING-AGENTS.md` at the repo root.
