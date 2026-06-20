---
name: docs-migrate
description: Classify, date, and move existing docs into the taxonomy layout (dry-run first)
argument-hint: "[--dry-run|--apply] [target, default .]"
---

# /docs-migrate

Classify existing docs by filename prefix, date them, and move them to `TYPE-NAME-DATE.md` in the
correct category folder.

**Always dry-run first, review the table, then apply:**
```bash
scripts/docs-migrate.sh --dry-run ${2:-.}      # review
scripts/docs-migrate.sh --apply  ${2:-.}       # git mv + markers + reference sweep
```

- Classification: `FEATURE→features`, `TESTING→testing`,
  `DESIGN/GAPS/ANALYSIS/REVIEW/INDEX/IMPLEMENTATION→reviews`, `CHANGE→changes`, `STUDY→studies`,
  `ARCHITECTURE→architecture`, `PLAN→PLANS`, `SUMMARY→root`.
- Unknown prefixes are listed **NEEDS-REVIEW** and never auto-moved — classify those by hand.
- Dates: `<!-- date -->` marker → git first-commit → date-in-filename → today.
- `--apply` uses `git mv` (history preserved) and runs a reference sweep; afterward, grep for any
  stale `docs/<old-name>` references. Then run `/docs-compile` on each touched folder.
