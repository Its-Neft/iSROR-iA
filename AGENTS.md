# AGENTS

## Mission

`iSROR-iA` is the standalone workspace for building the best Silkroad Online private-server skills, agents and knowledge base.

## Default entrypoint

Start with `skills/isror-command-center/SKILL.md` for any cross-domain task.

## Working rules

- read `knowledge/00_INDEX.md` before major work
- prefer canonical knowledge before making assumptions
- validate facts against real SQL, code or environment whenever possible
- capture stable findings back into `knowledge/`
- keep session discoveries in `knowledge/sessions/`
- never commit secrets from `.env`

## Database rules

- use `SILKROAD_R_SHARD` for runtime gameplay state
- use `SILKROAD_R_SYSTEMS` for custom systems and configs
- use `SILKROAD_R_CLIENT` for player-facing names and client references
- use `VanGuard` for runtime hooks and enforcement
- watch for collation conflicts on cross-database string joins

## Growth model

- add new skills when a workflow becomes reusable
- add new agents when a role becomes stable and distinct
- promote only validated learnings to canonical knowledge
