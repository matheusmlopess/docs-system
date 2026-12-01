# Changelog

All notable changes to **docs-system**. Versions are git tags + GitHub releases
(the release asset `docs-system-agent.zip` is the full-fidelity AgentFactory bundle).

## Unreleased
- **fix(manifest):** `agent/agent-manifest.json` `version` now says 1.0.2, matching the README and the
  latest release (it still said 1.0.0). The bundled skill keeps its own version.

## v1.0.2 — 2026-06-22
- **fix(migrate): collision guard.** If two source docs resolve to the same
  `TYPE-NAME-DATE` target, neither is moved — both are flagged `NEEDS-REVIEW` with a
  `[collision -> target]` note, so the later `git mv` can't silently overwrite the earlier file.

## v1.0.1 — 2026-06-22
- **fix(migrate):** classify `DOCUMENTATION-*` / `GLOSSARY` → `docs/documentation/`
  (governance docs, keep name); `DOCUMENTATION-VERIFICATION` → `reviews`.
- **feat(bootstrap):** self-contained — fetches the kit from the remote
  (`$DOCS_SYSTEM_REPO` / `$DOCS_SYSTEM_REF`) when only the scripts travel (e.g. imported into an agent).
- **feat:** `scripts/make-bundle.sh` + bundle ZIP attached to each release — full-fidelity
  AgentFactory import (skills + commands + docs + scripts).
- **docs:** correct AgentFactory commands (`import --from-git` / `import-skill … --to`);
  CONSUMING-AGENTS import-method findings.

## v1.0.0 — 2026-06-20
- Initial release — portable documentation system.
  - **kit:** taxonomy, templates, quick-start, registry skeleton, glossary skeleton, rule snippet.
  - **scripts:** `docs-bootstrap`, `docs-migrate`, `docs-compile`, `docs-append`.
  - **agent/:** AgentFactory-importable bundle (`SKILL.md` + commands + scripts + `agent-manifest.json`).
  - `PLAYBOOK.md`, `CONSUMING-AGENTS.md`.

---

## Known issues / upstream

- **AgentFactory `import --from-git` imports scripts only** (auto-retrofit drops the declared
  skills/commands/docs). Use the **bundle ZIP** for a full import. Tracked upstream:
  [AgentFactory#179](https://github.com/matheusmlopess/AgentFactory/issues/179).
