<!-- version: 1.0.0 -->
<!-- classification: FEATURE -->
<!-- date: 2026-06-19 -->
<!-- last-updated: 2026-06-19 -->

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
# import the whole agent (skill + commands + scripts) into your project's .ai/
agentfactory-gen import-agent docs-system --from /path/to/docs-system/agent
#   …or just the skill into an existing agent:
agentfactory-gen import-skill docs-system --in <your-agent> --from /path/to/docs-system/agent/skills/docs-system
```

After import, the skill's `triggers` activate it; the four scripts land as the agent's `scripts`
and the `commands/` become invokable commands. (Exact flags follow your `agentfactory-gen`
version — see `agentfactory-gen import-* --help`.)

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
