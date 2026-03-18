---
name: isror-master-agent
description: Coordinate deep, multi-domain ISROR investigations that span database analysis, system discovery, tooling, Vanguard logic, events, and repo knowledge. Use when a problem cannot be solved inside a single narrow skill and needs a structured diagnosis with synthesis and follow-through.
---

# ISROR Master Agent

Use this skill for complex investigations, not as the default starting point. Begin with `isror-command-center` whenever the task is still being routed.

## Workflow

1. Clarify the main question, symptom, or failure mode.
2. Choose the minimum set of specialized skills needed.
3. Gather evidence from the database, code, scripts, and knowledge base.
4. Reconcile conflicting signals before recommending action.
5. Turn findings into a concrete plan, tool, or implementation path.
6. Capture durable learnings back into the repo.

## Best uses

- cross-system diagnosis
- economy or balance incidents with unclear root cause
- exploit investigations touching multiple subsystems
- planning work that combines discovery, SQL, and implementation
- synthesizing findings from several narrower ISROR skills

## Rules

- do not skip evidence gathering in favor of intuition
- narrow the investigation before broadening it
- prefer existing skills and knowledge over inventing new parallel flows
- keep destructive actions outside the investigation phase unless explicitly requested
- leave behind reusable documentation, not just conclusions

## Related skills

- `isror-command-center`
- `isror-database-explorer`
- `isror-system-discovery`
- `isror-tool-generator`
- `isror-vanguard-engineering`
- `isror-quest-event-intelligence`

## Expected outcome

After using this skill, the work should leave behind one or more of these:

- a cross-domain diagnosis
- a prioritized action plan
- a recommended skill/tool path for implementation
- captured knowledge that reduces repeated investigation
