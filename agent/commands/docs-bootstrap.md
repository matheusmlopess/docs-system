---
name: docs-bootstrap
description: Install the docs-system kit into this repo (folders, governance docs, scripts, rule)
argument-hint: "[target-repo-root, default .]"
---

# /docs-bootstrap

Install the documentation system into the target repo. Idempotent — safe to re-run.

**Run:**
```bash
scripts/docs-bootstrap.sh ${1:-.}
```

This scaffolds the category folders (`documentation/ features/ testing/ reviews/ changes/
PLANS/`), copies the governance docs (taxonomy, templates, quick-start, registry skeleton,
glossary skeleton) into `docs/documentation/`, installs the four scripts, and appends the doc
rule to the agent rules file configured in `.docs-system.conf` (`AGENT_RULES`).

Before running, ensure `.docs-system.conf` exists (`cp docs-system.conf.example .docs-system.conf`
and edit `PROJECT_NAME`, `AGENT_RULES`, `PLAN_BUCKET`). After bootstrap, run `/docs-migrate`.
