---
name: isror-tool-generator
description: Design and build reusable ISROR admin, analysis, monitoring, and safety tools across SQL, scripts, dashboards, and diagnostics. Use when the task requires turning repeated manual work or discovered server risks into a concrete internal tool with safe operating rules.
---

# ISROR Tool Generator

Use this skill after the problem is understood well enough to justify automation or a reusable internal tool.

## Workflow

1. Confirm the operational problem and the users of the tool.
2. Identify the minimum reliable inputs, outputs, and safeguards.
3. Choose the narrowest implementation surface: SQL, script, dashboard, or hybrid.
4. Build for observability first, then add mutation only when justified.
5. Document operating assumptions and capture reusable patterns.

## Good fits

- exploit or anomaly detectors
- admin SQL helpers
- event management utilities
- dashboards and reporting scripts
- migration and maintenance helpers
- repeatable diagnostics for gameplay or operations issues

## Rules

- prefer read-only tooling when possible
- add confirmations or guardrails for destructive paths
- build around real schema and workflow constraints, not idealized ones
- document dependencies, execution context, and rollback expectations
- do not automate a process that is still poorly understood

## Expected outcome

After using this skill, the work should leave behind one or more of these:

- a reusable internal tool
- a safer workflow for recurring tasks
- a documented operational script or query set
- a clearer path from discovery to implementation
