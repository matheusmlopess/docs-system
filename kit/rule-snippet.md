## Header markers (classification / date / last-updated) — MANDATORY

Every `.md` document MUST carry the metadata markers defined by
**`{{TAXONOMY_PATH}}`**, directly under the H1 title:

```markdown
<!-- version: x.y.z -->
<!-- classification: TYPE -->      <!-- FEATURE | TESTING | DESIGN | GAPS | ANALYSIS | CHANGE | STUDY | REVIEW | ARCHITECTURE | SUMMARY | PLAN -->
<!-- date: YYYY-MM-DD -->
<!-- last-updated: YYYY-MM-DD -->
```

Discipline (this is the single source of truth for the date fields):

```
┌─ Marker discipline ──────────────────────────────────────────────────────┐
│ • date         → CREATION date. Set ONCE. NEVER change it afterwards.     │
│ • last-updated → equals `date` on day one. On EVERY subsequent edit,      │
│                  update ONLY this field to the edit date.                 │
│ • version      → bump per semver on meaningful edits.                     │
│ • classification → the taxonomy doc type (see DOCUMENTATION-TAXONOMY.md). │
│ • Format       → ISO 8601 date YYYY-MM-DD.                                │
└───────────────────────────────────────────────────────────────────────────┘
```

**Only `last-updated` (and `version`) may change after creation.** Altering `date` is a rule
violation. When backfilling onto a pre-existing doc, derive `date` from the first commit:
`git log --diff-filter=A --format=%ad --date=short -- <file> | tail -1`.

Applies to ALL `.md` under `docs/`, `specs/`, and `.ai/`. Before creating a doc, **search the
registry** (`{{REGISTRY_PATH}}`); after creating one, **add a registry entry**
(see `{{QUICKSTART_PATH}}` Steps 2 & 5).

---

## Regenerate the folder compendium — MANDATORY after any doc change

After you **create or edit** any doc under a `docs/<folder>/`, regenerate that folder's master
compendium and include it in the same commit:

```bash
scripts/docs-compile.sh docs/<folder>      # or: scripts/docs-compile.sh <path/to/the/doc.md>
```

This rebuilds `docs/<folder>/MEMORIAL.md` (date-ordered compendium + index + glossary). The script
is a deterministic, idempotent rebuild — it auto-picks-up the new doc, never duplicates, and
re-sorts by date. **Do not hand-edit `MEMORIAL.md`.** Commit the regenerated file alongside the
doc that triggered it. (See `docs/documentation/README.md` → "Scripts".)

---

