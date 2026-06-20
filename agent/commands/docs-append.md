---
name: docs-append
description: Add a doc as a link line to its folder README index (idempotent)
argument-hint: "<doc.md> [\"one-line summary\"]"
---

# /docs-append

Register a single doc into its folder's master `README.md` index (the lightweight alternative to
a full `MEMORIAL` rebuild).

**Run:**
```bash
scripts/docs-append.sh ${1:?doc path} ${2:+"$2"}
```

Appends `- [file](file) · [[wikilink]] — summary` before the README's `## Reference` section,
idempotently, and bumps the README's `last-updated`. For the full compendium, use `/docs-compile`
instead.
