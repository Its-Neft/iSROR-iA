---
name: isror-ai-system
description: Archive and umbrella reference for the original ISROR AI framework modules, prompts, and legacy subsystem notes. Use when migrating older ISROR AI material, tracing historical module names, or mapping archive content into the current command-center-based skill system.
---

# ISROR AI System

Treat this skill as a legacy framework map, not as the default entry point.

## When to use it

Use it when the task involves one or more of these:

- translating older ISROR AI terminology into the current repo structure
- finding where a historical module lives inside the archive
- reusing legacy notes, prompts, or module stubs
- migrating useful content into modern ISROR skills or `knowledge/`

For normal operational work, start with `skills/isror-command-center`.

## Workflow

1. Identify the old module, prompt, or document name.
2. Map it to the closest current skill or knowledge area.
3. Reuse only the stable parts of the archive.
4. Move durable findings into `knowledge/` or a maintained skill reference.
5. Avoid expanding the archive unless the task is specifically historical.

## Archive map

- `agents/`: legacy agent prompts
- `analytics/`: historical report concepts
- `core/`: old orchestration concepts
- `database/`: database-analysis notes and query library stubs
- `events/`: event-system concepts
- `knowledge/`: early AI notes
- `modules/`: legacy module names that now overlap with focused skills
- `security/`: older exploit and bot-detection notes
- `tools/`: seed admin/debugging utilities

## Migration rules

- prefer `isror-command-center` for orchestration
- prefer `isror-database-explorer` for SQL and schema work
- prefer `isror-system-discovery` for server/system mapping
- prefer `isror-tool-generator` for building reusable tools
- prefer `isror-vanguard-engineering` and `isror-quest-event-intelligence` for domain-specific implementation work
- treat archive content as raw source material until verified against the current repo and runtime

## Expected outcome

After using this skill, the work should leave behind one or more of these:

- a clear mapping from legacy names to current skills
- archived content promoted into maintained references
- fewer duplicated concepts across the repo
