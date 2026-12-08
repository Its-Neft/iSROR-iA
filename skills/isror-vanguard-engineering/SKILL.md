---
name: isror-vanguard-engineering
description: Design, extend and debug Vanguard-R Lua systems for Silkroad, including events, control hooks, Redis-backed validation, timers, spawns, packet filters and practical anti-abuse flows.
---

# ISROR Vanguard Engineering

Use this skill when the task involves:

- Vanguard-R Lua scripting
- `RegisterEvent(...)` hooks
- `_Control` validations and blockers
- custom events, registrations, timers and counters
- Redis-backed anti-spam or anti-bot logic
- packet filtering in Vanguard
- local Vanguard Lua systems such as chat cooldown, captcha, kill trackers or teleport restrictions

## Base workflow

1. Read the canonical knowledge first:
   - `knowledge/vanguard/VANGUARD_API_SURFACE.md`
   - `knowledge/vanguard/VANGUARD_EVENT_SYSTEM_PATTERNS.md`
   - `knowledge/vanguard/VANGUARD_HOOK_MAP.md`
2. Identify the narrowest stable API family:
   - Event
   - Player
   - Item
   - Misc
   - Pet
   - Skill
   - Packet
3. Prefer event hooks before packet filters.
4. If the hook ends in `_Control`, decide explicitly whether the flow should fail open or fail closed.
5. Key temporary state by `CharID` or `JID`, not transient objects.
6. Use `API_SpawnObjectByKey` and cleanup keys for reversible event spawns.
7. Keep notices and side effects separate from validation logic.
8. Capture any stable new behavior back into knowledge.

## What this skill is good at

- building daily or timed event systems
- access restrictions by job, item, region, timer or captcha
- kill tracking and threshold systems
- custom registration flows
- boss spawning and cleanup
- event counters and on-screen timers
- safe reward and item consumption logic
- deciding when packet filters are justified

## Non-negotiable rules

- always use a unique hook key in `RegisterEvent`
- treat `_Control` hooks as blockers and document the return path
- prefer async DB paths over `API_ExecuteVanguardQuery_MainThread`
- do not use packet filters until opcode and payload order are known
- document Redis keys and TTLs when temporary state is introduced
- validate empty inventory paths before giving rewards
- pair every keyed spawn with a removal strategy

## References

- `skills/isror-vanguard-engineering/references/api-map.md`
- `skills/isror-vanguard-engineering/references/event-patterns.md`
- `skills/isror-vanguard-engineering/references/script-samples.md`
- `skills/isror-vanguard-engineering/references/open-questions.md`

## Expected outcome

After using this skill, the work should leave behind one or more of these:

- a safer Vanguard Lua script
- a validated hook or API choice
- a better event-system design
- an updated Vanguard knowledge note
