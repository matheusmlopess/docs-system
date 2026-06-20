# docs-system

A portable kit that installs a complete **documentation system** into any repo:
classification taxonomy, header markers, the **PLAN** doc type, category folders, per-folder
`README` indexes, a central `GLOSSARY`, and per-folder `MEMORIAL` compendiums — plus a doc rule
wired into the project's agent file.

## Quick start

```bash
git clone https://github.com/matheusmlopess/docs-system ~/docs-system
cd <your-repo>
cp ~/docs-system/docs-system.conf.example .docs-system.conf   # edit it
~/docs-system/scripts/docs-bootstrap.sh .
scripts/docs-migrate.sh --dry-run .      # review
scripts/docs-migrate.sh --apply .
for d in documentation features testing reviews changes PLANS; do scripts/docs-compile.sh "docs/$d"; done
```

See **[PLAYBOOK.md](PLAYBOOK.md)** for the full procedure, configuration, verification, and revert.

## Use it as an agent / skill

The capability is also packaged as a **portable agent** (`agent/`) so harnesses can consume it as
a **skill**, as **commands**, or as raw **scripts** — see **[CONSUMING-AGENTS.md](CONSUMING-AGENTS.md)**.

```bash
# AgentFactory — import the agent bundle (skill + commands + scripts)
agentfactory-gen import-agent docs-system --from /path/to/docs-system/agent

# Claude Code — drop in the skill + slash commands
cp -r agent/skills/docs-system .claude/skills/docs-system
cp agent/commands/*.md .claude/commands/        # /docs-bootstrap /docs-migrate /docs-compile /docs-append
```

`agent/` layout: `agent-manifest.json` · `skills/docs-system/SKILL.md` (triggers + workflow) ·
`commands/docs-*.md` (one per script) · `scripts/docs-*.sh` · `docs/SKILL-DOCS-SYSTEM.md`.

## What's in here

```
scripts/
  docs-bootstrap.sh   install the kit into a target repo (idempotent)
  docs-migrate.sh     classify/date/move existing docs (--dry-run default, --apply)
  docs-compile.sh     build a folder's MEMORIAL.md compendium (date-ordered)
  docs-append.sh      add a doc to its folder README index
kit/
  documentation/      TAXONOMY · TEMPLATES · QUICK-START · REGISTRY(skeleton) · GLOSSARY(skeleton) · README
  rule-snippet.md     the doc rule appended to the target's agent file
docs-system.conf.example   per-repo knobs
PLAYBOOK.md                the procedure
```

## How the compendium generator works

`docs-compile.sh` reads every doc in a folder, sorts by creation date, and rewrites a single
`MEMORIAL.md` with a clickable index + glossary link + every doc's full text. It's a
**deterministic rebuild**, so it's idempotent, auto-includes new docs, never duplicates, and
re-sorts by date. `--clean <folder>` removes a compendium.

## License

Use freely.
