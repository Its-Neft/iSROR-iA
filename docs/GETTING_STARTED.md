# Getting Started

## First use

1. Copy `.env.example` to `.env`.
2. Review `AGENTS.md`.
3. Open `skills/isror-command-center/SKILL.md`.
4. Read `knowledge/00_INDEX.md`.

## Daily workflow

1. Start from the command center skill.
2. Route to the right skill, agent or knowledge file.
3. Validate against SQL Server, code or client references.
4. Solve the task.
5. Capture any reusable learning.

## Useful commands

```bash
node scripts/knowledge/rebuild-index.js
node scripts/knowledge/new-entry.js session "session title"
node scripts/knowledge/new-entry.js decision "decision title"
node scripts/knowledge/new-entry.js system "system title"
```

## What to avoid

- committing secrets
- mixing provisional findings into canonical docs
- assuming cross-database collations match
- relying only on codenames when `SILKROAD_R_CLIENT` can provide player-readable names
