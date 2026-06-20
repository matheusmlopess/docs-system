<!-- version: 1.0.0 -->
<!-- classification: REVIEW -->
<!-- review-type: REFERENCE -->
<!-- date: 2026-06-19 -->
<!-- last-updated: 2026-06-19 -->

# Taxonomy quick reference

## Doc types → folder → filename

| Type | Folder | Filename |
|---|---|---|
| FEATURE | `docs/features/` | `FEATURE-<NAME>-<DATE>.md` |
| TESTING | `docs/testing/` | `TESTING-<NAME>-<DATE>.md` |
| DESIGN | `docs/reviews/` | `DESIGN-<NAME>-<DATE>.md` |
| GAPS | `docs/reviews/` | `GAPS-<NAME>-<DATE>.md` |
| ANALYSIS | `docs/reviews/` | `ANALYSIS-<TYPE>-<NAME>-<DATE>.md` |
| REVIEW | `docs/reviews/` | `REVIEW-<ASPECT>-<DATE>.md` |
| CHANGE | `docs/changes/` | `CHANGE-<NAME>-<DATE>.md` |
| STUDY | `docs/studies/` | `STUDY-<NAME>-<DATE>.md` |
| ARCHITECTURE | `docs/architecture/` | `ARCHITECTURE-<NAME>-<VER>-<DATE>.md` |
| SUMMARY | `docs/` | `SUMMARY-<NAME>-<DATE>.md` |
| PLAN | `docs/PLANS/` | `PLAN-<NN>-<NAME>.md` |

## Required header markers (under the H1)

```markdown
<!-- version: 1.0.0 -->
<!-- classification: TYPE -->
<!-- date: YYYY-MM-DD -->        # creation date — set once, never change
<!-- last-updated: YYYY-MM-DD -->  # changes on every edit
```

## Plan buckets

- `docs/PLANS/` — **document plans** (`PLAN-*`), pending approval.
- `{{PLAN_BUCKET}}` — **approved plans**, dated `YYYY-MM-DD-<name>.md`. On approval, a docs/PLANS
  plan is moved here and renamed.
