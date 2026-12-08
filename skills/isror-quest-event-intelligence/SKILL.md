---
name: isror-quest-event-intelligence
description: Domain skill for Silkroad quest and event Lua authoring, reverse engineering and integration. Use it when the user needs real quest.lua or event.lua structure, registration in @Questlist.lua or @Eventlist.lua, mission definitions, dialogue menus, reward hooks, or bridging Lua with _RefQuest, _RefQuestReward and client strings.
---

# iSROR Quest and Event Intelligence

Use this skill for Silkroad quest and event Lua work that must look and behave like real server scripts, not generic Lua.

## What this skill is for

- reverse engineering quest and event Lua from decompiled Silkroad sources
- authoring new `QNO_*` and `QEV_*` scripts with real function patterns
- generating registration snippets for `@Questlist.lua` and `@Eventlist.lua`
- mapping NPC, monster and item `CodeName128` values into quest logic
- connecting Lua quests with SQL reward and client text work when needed
- deciding when a feature belongs in the quest lane versus the event conversation lane
- mapping server quest work into client textdata and media follow-up

## Recommended workflow

1. Read the canonical map first:
   - [../../../knowledge/quests/QUEST_MASTER_STRUCTURE.md](../../../knowledge/quests/QUEST_MASTER_STRUCTURE.md)
   - [../../knowledge/quests/QUEST_SYSTEM_MAP.md](../../knowledge/quests/QUEST_SYSTEM_MAP.md)
2. Open [references/source-repo-map.md](references/source-repo-map.md) and [references/useful-example-index.md](references/useful-example-index.md).
3. Pick the correct lane:
   - normal quest -> [references/quest-function-cheatsheet.md](references/quest-function-cheatsheet.md)
   - event script -> [references/event-function-cheatsheet.md](references/event-function-cheatsheet.md)
4. Review integration and client mapping:
   - [references/integration-checklist.md](references/integration-checklist.md)
   - [references/client-textdata-mapping.md](references/client-textdata-mapping.md)
5. If the request depends on community-only patterns, read [references/community-guide-findings.md](references/community-guide-findings.md) and mark uncertainty explicitly.
6. Copy the nearest template from `assets/templates/`.
7. Keep naming aligned with the repo:
   - file names like `@SN_QNO_*.lua` or `@SN_QEV_*.lua`
   - function names like `QNO_*` or `QEV_*`
   - quest registration in `@Questlist.lua`
   - event registration in `@Eventlist.lua`
8. Produce all integration artifacts together whenever possible:
   - Lua script
   - registration snippet
   - string id inventory
   - SQL checklist for `_RefQuest` / `_RefQuestReward` / `_RefQuestRewardItems`
   - client textdata notes when the quest must be carried into media
9. Use [references/integration-checklist.md](references/integration-checklist.md) before finalizing.

## Important operating rules

- Prefer the exact observed native function names, including Joymax typos like `LuaSetStartCodition` and `LuaSetAchievedSkillPont`, unless the target engine clearly differs.
- Reuse the mission style already proven by the source repo before inventing custom control flow.
- For combat quests, prefer `LuaSetMissionData_EX` or `LuaSetCollectionItemMissionData` over custom kill tracking unless the engine requires custom hooks.
- For pure dialogue quests, prefer `LuaSetDialLogMissionData` with `InsertQuestMenuStringList`.
- For delivery quests, prefer `LuaSetDeliverMissionData` and make the mission NPC explicit.
- For event scripts, follow the menu flow shown in the decompiled event files: event definition, NPC insert, menu strings, callback registration, inventory checks, reward dispatch.
- When a quest family already mirrors reward values in Lua and `_RefQuestReward`, keep both layers aligned instead of choosing one blindly.
- Do not claim support for unvalidated enums just because they exist in `@Define.lua`.
- If client export matters, remember that `SR_Db2Media` currently covers `_RefQuest` and reward tables but not the `_TextQuest_*` tables by default.

## What to read next

- [../../../knowledge/quests/QUEST_MASTER_STRUCTURE.md](../../../knowledge/quests/QUEST_MASTER_STRUCTURE.md)
- [references/useful-example-index.md](references/useful-example-index.md)
- [references/quest-function-cheatsheet.md](references/quest-function-cheatsheet.md)
- [references/event-function-cheatsheet.md](references/event-function-cheatsheet.md)
- [references/integration-checklist.md](references/integration-checklist.md)
- [references/client-textdata-mapping.md](references/client-textdata-mapping.md)
- [references/community-guide-findings.md](references/community-guide-findings.md)

## Useful companion skills

- `silkroad-script-ui-reference` for broader Lua and client script reference
- `isror-database-explorer` when quest rewards, items, mobs, NPCs or strings must be verified in SQL

## Output standard

When using this skill, the preferred final package is:

- a production-oriented Lua file
- the registration line(s)
- required string ids grouped by NPC / talk / condition
- SQL notes for `_RefQuest`, `_RefQuestReward` and `_RefQuestRewardItems` when applicable
- client text mapping notes when the feature must ship to the game client
- an explicit confidence label when any part of the solution depends on community-only patterns
