<!-- version: 1.0.0 -->
<!-- classification: FEATURE -->
<!-- date: 2026-06-19 -->
<!-- last-updated: 2026-06-22 -->

# Consuming docs-system from an agent

The same capability, exposed three ways so **each harness consumes it however it's configured** —
as a **skill**, as **commands**, or as raw **scripts**. Pick the row for your agent.

```
                          ┌────────────────────────────────────────────┐
   docs-system repo  ───► │ agent/                                      │
                          │   skills/docs-system/SKILL.md  (skill)      │
                          │   commands/docs-*.md           (commands)   │
                          │   scripts/docs-*.sh            (scripts)    │
                          │   agent-manifest.json          (agent)      │
                          └───────────────┬────────────────────────────┘
                                          │
        ┌─────────────────────────────────┼─────────────────────────────────┐
        ▼                                 ▼                                 ▼
   AgentFactory                      Claude Code                       Generic / any CLI
   import the agent/skill            drop in the skill + commands       run the scripts
```

## AgentFactory (`agentfactory-gen`)

The `agent/` directory is a ready-to-import agent bundle (matches the `agent-manifest.json`
schema with `resources.skills/commands/scripts/docs`).

```bash
# ✅ FULL import (skills + commands + docs + scripts) — use a pre-built bundle ZIP:
agentfactory-gen import dist/docs-system-agent.zip --allow-scripts
#   build it first if needed:  scripts/make-bundle.sh
#   (the bundle ZIP is also attached to each GitHub release)

# ⚠️ from-git auto-retrofit imports SCRIPTS ONLY (it regenerates its own manifest):
agentfactory-gen import --from-git https://github.com/matheusmlopess/docs-system --allow-scripts

# just the skill into an existing agent:
agentfactory-gen import-skill ./agent/skills/docs-system --to <your-agent>
```

> **Tested (agentfactory-gen 0.3.2):** `import <bundle.zip>` → `4 skills, 4 commands, 1 doc, 4
> scripts`. `import --from-git <url>` → **scripts only** (auto-retrofit). `--from-git` requires an
> `https://`/`git@`/`ssh://` URL — a local path is rejected, so for a **local** import use the
> bundle ZIP. After a full import the skill's `triggers` activate it and `commands/` are invokable.
> Also verified: `import <bundle.zip>` into a **clean repo with no `.ai/`** auto-creates the harness.
> The `--from-git` scripts-only behaviour is tracked upstream:
> [AgentFactory#179](https://github.com/matheusmlopess/AgentFactory/issues/179).

## Claude Code

- **As a skill:** copy `agent/skills/docs-system/` → `.claude/skills/docs-system/` (the `SKILL.md`
  frontmatter `triggers`/`description` make it auto-activate). Or reference it from `CLAUDE.md`.
- **As slash commands:** copy `agent/commands/*.md` → `.claude/commands/` → `/docs-bootstrap`,
  `/docs-migrate`, `/docs-compile`, `/docs-append`.
- **Scripts:** `agent/scripts/*.sh` are the implementation the commands call.

## Cursor / Windsurf / other rule-based agents

- Add the rule snippet (`kit/rule-snippet.md`) to your agent rules (`.cursorrules` / `AGENTS.md`).
- Expose the four scripts in `scripts/` and reference them from the rule.

## Generic / no agent

Just use the scripts directly (see `PLAYBOOK.md`):

```bash
scripts/docs-bootstrap.sh .     # install
scripts/docs-migrate.sh --dry-run . ; scripts/docs-migrate.sh --apply .
scripts/docs-compile.sh docs/<folder>
```

---

## What the agent should do (behavioural contract)

1. On "set up documentation / organize docs / doc system" → run **bootstrap**, then **migrate
   --dry-run**, present the table, get confirmation, then **migrate --apply**, then **compile** all
   folders.
2. On **any doc create/edit** → run **compile** on that folder and commit the regenerated
   `MEMORIAL.md` with the doc (this rule is also installed into the target's agent-rules file).
3. Migration is review-gated: never `--apply` without a dry-run first; unknown-prefix docs are
   surfaced as NEEDS-REVIEW for a human decision.
