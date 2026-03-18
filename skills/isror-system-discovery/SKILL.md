---
name: isror-system-discovery
description: Discover and map Silkroad or ISROR server systems such as PvP, jobs, economy, guilds, events, quests, and their dependencies. Use when the task requires understanding how systems fit together before balancing, refactoring, documenting, or generating tooling.
---

# ISROR System Discovery

Use this skill when the task is about system boundaries, mechanics, dependencies, or architecture rather than one isolated file or query.

## Workflow

1. Identify the target system or subsystem.
2. Trace the main tables, scripts, configuration points, and runtime hooks.
3. Map dependencies, side effects, and overlap with other systems.
4. Separate confirmed mechanics from assumptions.
5. Capture the resulting map in reusable knowledge.

## What this skill is good at

- mapping PvP, job, guild, event, quest, and economy systems
- finding which components influence a gameplay outcome
- documenting formulas, triggers, and configuration surfaces
- identifying where balancing or tooling work should attach

## Rules

- do not call a system understood until its data and execution paths are both traced
- prefer narrow subsystem maps over vague all-server summaries
- label assumptions clearly when code or data is incomplete
- hand off to narrower implementation skills once the map is stable

## Expected outcome

After using this skill, the work should leave behind one or more of these:

- a system map
- a dependency outline
- a list of key tables, scripts, or hooks
- reusable notes for balance or tooling work
