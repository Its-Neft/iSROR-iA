---
name: isror-database-explorer
description: Explore Silkroad or ISROR SQL Server databases, schema relationships, player data, economy tables, and anomalies. Use when the task requires inspecting tables, tracing dependencies, profiling data quality, investigating exploits, or building safe read-oriented SQL understanding before making changes.
---

# ISROR Database Explorer

Use this skill after `isror-command-center` has identified that the task is primarily database-driven.

## Workflow

1. Start in read-oriented mode and confirm the target database or table set.
2. Inspect schema, keys, naming patterns, and likely relationships.
3. Trace the business meaning of the data against game systems.
4. Check for anomalies, exploit signatures, or impossible states.
5. Capture durable findings in `knowledge/database/` when they will help future work.

## What this skill is good at

- documenting table structure and column meaning
- finding foreign-key-like relationships in legacy schemas
- tracing player, guild, item, economy, and event data paths
- surfacing duplicates, impossible values, or suspicious distributions
- preparing safe SQL investigation before tooling or fixes are built

## Rules

- prefer read-only queries first
- treat naming conventions as hints, not truth
- validate findings against real row samples before concluding behavior
- separate schema discovery from remediation plans
- record stable table maps or query patterns back into knowledge

## Expected outcome

After using this skill, the work should leave behind one or more of these:

- a clearer schema map
- validated SQL investigation notes
- anomaly findings tied to concrete tables
- reusable database knowledge for later tasks
