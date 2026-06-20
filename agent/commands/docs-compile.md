---
name: docs-compile
description: Rebuild a folder's MEMORIAL.md compendium (date-ordered index + glossary + bodies)
argument-hint: "<folder|doc.md>  (or --clean <folder>)"
---

# /docs-compile

(Re)build the date-ordered compendium for a docs folder. **Run this after creating or editing any
doc** (mandatory) and commit the regenerated `MEMORIAL.md` with the doc.

**Run:**
```bash
scripts/docs-compile.sh ${1:?folder or doc path}
# all folders:
for d in documentation features testing reviews changes PLANS; do scripts/docs-compile.sh "docs/$d"; done
# revert one:
scripts/docs-compile.sh --clean docs/<folder>
```

It is a deterministic rebuild — idempotent, auto-includes new docs, never duplicates, re-sorts by
date. Do **not** hand-edit `MEMORIAL.md`. Pass a folder or any doc path (the doc's parent folder
is compiled).
