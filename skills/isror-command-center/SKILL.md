---
name: isror-command-center
description: Main entry skill for iSROR-iA. Routes Silkroad Online work across SQL, VanGuard, events, security, client references and curated repo knowledge, then captures reusable learnings.
---

# iSROR Command Center

Main entry point for Silkroad / ISROR work in this repository.

## When to use it

Use it when the task involves one or more of these areas:

- SQL Server analysis or query building
- VanGuard hooks or enforcement logic
- event systems and automation
- multiaccount, exploit or security work
- client text resolution through `SILKROAD_R_CLIENT`
- knowledge capture for future reuse

## Base workflow

1. Open `knowledge/00_INDEX.md`.
2. Read the closest canonical knowledge files.
3. Inspect real code, SQL objects or environment details.
4. Solve the task.
5. Capture learnings:
   - use `knowledge/sessions/` for provisional findings
   - update canonical files for stable findings
6. Rebuild the index:

```bash
node scripts/knowledge/rebuild-index.js
```

## Knowledge rules

- stable knowledge goes in `knowledge/systems/`, `knowledge/vanguard/`, `knowledge/database/`, `knowledge/security/`, `knowledge/operations/`
- technical decisions go in `knowledge/decisions/`
- session findings go in `knowledge/sessions/`
- do not commit secrets, passwords or volatile tokens

For more detail, read:

- `skills/isror-command-center/references/workflow.md`
- `skills/isror-command-center/references/routing-map.md`
- `skills/isror-command-center/references/knowledge-rules.md`

## Reusable project assets

- `knowledge/operations/WORKING_PROTOCOL.md`
- `knowledge/database/SILKROAD_R_CLIENT.md`
- `knowledge/vanguard/VANGUARD_HOOK_MAP.md`
- `systems/sql/`
- `docs/`

## Expected outcome

Every important task should leave one or more of these behind:

- better SQL or code
- updated docs
- new reusable knowledge
- a recorded technical decision
