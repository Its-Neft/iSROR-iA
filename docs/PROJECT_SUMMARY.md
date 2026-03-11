# iSROR-iA Project Summary

## What this repo is

`iSROR-iA` is a standalone repository for Silkroad Online private-server intelligence work.

It packages:

- skills
- agents
- curated knowledge
- seed SQL systems
- onboarding docs
- environment templates

## What was seeded from `E:\ISROR_Tools`

- canonical knowledge from `knowledge/`
- knowledge maintenance scripts from `scripts/knowledge/`
- SQL seed systems from `scripts/sql/`
- key ISROR and Silkroad skills from `.claude/skills/`
- seed docs for events, database and command-center workflows

## Initial strengths

- knowledge-first workflow
- client-name resolution through `SILKROAD_R_CLIENT`
- collation conflict awareness for cross-database joins
- reusable SQL event system seeds
- agent and skill structure ready for expansion

## Next recommended steps

- refine each copied skill to remove old-path assumptions
- add more client-database reference maps
- add validated query libraries per database
- add test prompts and review checklists for each agent
- document packet, UI and PK2 workflows in a more curated way
