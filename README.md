# iSROR-iA

Curated Silkroad Online private-server intelligence workspace for skills, agents, knowledge and system design.

This repository is meant to become a long-term operating system for:

- SQL and database work
- VanGuard integrations
- event design and automation
- exploit detection and gameplay enforcement
- client data resolution through `SILKROAD_R_CLIENT`
- reusable knowledge capture

## Canonical skill system

This repository now treats `skills/` as a consolidated ISROR skill system with one main entry point and a small set of focused companion skills.

- Main entry: `skills/isror-command-center`
- Core orchestration: `isror-master-agent`, `isror-system-discovery`, `isror-tool-generator`
- Domain specialization: `isror-database-explorer`, `isror-vanguard-engineering`, `isror-quest-event-intelligence`
- Silkroad references: packet, script UI, security, JMXPACK, Joymax formats
- Legacy archive: `skills/isror-ai-system`

See `skills/REGISTRY.md` for the current routing model.

## Core layout

- `skills/`: reusable task instructions and reference skills
- `agents/`: role-oriented agent prompts for orchestration and specialization
- `knowledge/`: canonical knowledge, session notes, templates and decisions
- `systems/sql/`: seed SQL systems and reusable server-side artifacts
- `docs/`: onboarding, summaries, maps and seed documentation
- `scripts/knowledge/`: project maintenance tooling

## Quick start

1. Copy `.env.example` to `.env`.
2. Fill database connection values if needed.
3. Start with `skills/isror-command-center/SKILL.md`.
4. Read `knowledge/00_INDEX.md`.
5. Rebuild the knowledge index after major changes:

```bash
node scripts/knowledge/rebuild-index.js
```

## Seeded from

This project was seeded from working assets inside the broader `E:\\ISROR_Tools` workspace, then reorganized into a standalone repository.

See:

- `docs/PROJECT_SUMMARY.md`
- `docs/GETTING_STARTED.md`
- `docs/REPO_MAP.md`
- `references/SOURCE_ASSETS.md`
