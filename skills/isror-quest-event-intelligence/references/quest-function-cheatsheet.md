# Quest Function Cheatsheet

This file captures real quest function patterns observed in `C:\Users\Darwin Paulino\Desktop\Libre!\Quests_SroR`.

## Confirmed constants worth remembering

- `QSC_LEVEL`
- `QSC_QUEST`
- `QSC_SYSTEM`
- `QSC_JOB_LEVEL`
- `QSC_MAX_LEVEL`
- `QSC_DAILY`
- `MISSION_TYPE_DIALOG`
- `MISSION_TYPE_KILL_MONSTER`
- `MISSION_TYPE_GATHER_ITEM_FROM_MONSTER`
- `MISSION_TYPE_DELIVER_ITEM`
- `MISSION_TYPE_KILL_PLAYER`
- `MISSION_TYPE_TALISMANCOLLECTION`
- `MONSTER_CLASS_NORMAL`
- `MONSTER_CLASS_CHAMPION`
- `MONSTER_CLASS_UNIQUE`
- `OBJ_JOBSTATE_TRADER`
- `OBJ_JOBSTATE_HUNTER`
- `OBJ_JOBSTATE_ROBBER`
- `EVENT_UNIQUE_DEAD`
- `MKP_LEVEL`
- `MKP_JOB`
- `MKP_REGION`

## Core quest bootstrap

```lua
function QNO_AR_001()
    QUESTID = LuaGetQuestID("QNO_AR_001")
    LuaSetStartCodition(2, QSC_QUEST, QSC_LEVEL, 121, 121)
end
```

Notes:

- `LuaSetStartCodition` is spelled exactly like that in the source.
- Common base gating uses `QSC_QUEST` and `QSC_LEVEL`.
- Daily quests can add `QSC_MAX_LEVEL`.
- Job quests often add separate helper calls like `LuaSetJobTypeStartCondition`.

## Start method and NPC registration

Single NPC start:

```lua
QM_CONVERSATION = 1
LuaSetStartMethod(QM_CONVERSATION, 1, "NPC_START_CODE")
LuaQuestInsertNpc(1, "NPC_START_CODE")
LuaInsertMissionOrCompleteNpc("NPC_START_CODE")
```

Two-NPC flow:

```lua
LuaSetStartMethod(QM_CONVERSATION, 2, "NPC_START_CODE", "NPC_COMPLETE_CODE")
LuaQuestInsertNpc(2, "NPC_START_CODE", "NPC_COMPLETE_CODE")
LuaInsertMissionOrCompleteNpc("NPC_COMPLETE_CODE")
LuaInsertMissionNPC("NPC_COMPLETE_CODE")
```

Multi-city completion list:

```lua
LuaSetStartMethod(QM_CONVERSATION, 5, "NPC_CH_DAYMISSION", "NPC_KT_DAYMISSION", "NPC_WC_DAYMISSION", "NPC_EU_DAYMISSION", "NPC_CA_DAYMISSION")
LuaQuestInsertNpc(5, "NPC_CH_DAYMISSION", "NPC_KT_DAYMISSION", "NPC_WC_DAYMISSION", "NPC_EU_DAYMISSION", "NPC_CA_DAYMISSION")
LuaInsertMissionCompleteNpcList(5, "NPC_CH_DAYMISSION", "NPC_KT_DAYMISSION", "NPC_WC_DAYMISSION", "NPC_EU_DAYMISSION", "NPC_CA_DAYMISSION")
```

## Mission count and completion limits

```lua
LuaSetAchievementLimit(2)
LuaSetMissionDataSize(QUESTID, 1)
```

Observed related helpers:

- `LuaSetAchievementLimit`
- `LuaSetMissionDataSize`
- `LuaSetMissionCompleteNum`
- `LuaSetDivideType`
- `LuaSetFlagRewardInProgress`

## Dialogue mission

Observed in `@SN_QNO_AR_001.lua`:

```lua
LuaSetDialLogMissionData(QUESTID, 0, MISSION_TYPE_DIALOG, "SN_CON_QNO_AR_001_1", 1, "SN_TALK_QNO_AR_001_05")
```

## Kill mission

Generic kill form:

```lua
LuaSetMissionData_EX(QUESTID, 0, MISSION_TYPE_KILL_MONSTER, "SN_CON_QNO_AR_010_1", 1, "MOB_CODE", 0, 390, 0, 1)
```

Class-based kill form:

```lua
LuaSetMissionData_EX(QUESTID, 0, MISSION_TYPE_KILL_MONSTER, "SN_CON_QNO_AM_FERRY1_1_01", 1, "MOB_CODE", 1, MONSTER_CLASS_NORMAL, 30, 1, 1)
LuaSetMissionData_EX(QUESTID, 1, MISSION_TYPE_KILL_MONSTER, "SN_CON_QNO_AM_FERRY1_1_02", 1, "MOB_CODE", 1, MONSTER_CLASS_CHAMPION, 10, 1, 1)
```

Unique kill form:

```lua
LuaSetMissionData(QUESTID, 0, MISSION_TYPE_KILL_MONSTER, "SN_CON_QNO_SD_MA_016_1", 1, "MOB_SD_APIS", 0, MONSTER_CLASS_UNIQUE, 1, 0)
```

Use `LuaSetMissionData_EX` for common kill families and copy the nearest proven family before generalizing by hand.

## Collect item from monster

Single mob source:

```lua
LuaSetCollectionItemMissionData(QUESTID, 0, MISSION_TYPE_GATHER_ITEM_FROM_MONSTER, "SN_CON_QNO_AR_011_1", 1, "NPC_AR_FARMER1", 1, 180, "ITEM_QNO_AR_011_01", "MOB_AR_BARUSWOLF_ADONIS1_CLONE", 50)
```

Multi-source daily pattern:

```lua
LuaSetCollectionItemMissionData(QUESTID, 0, MISSION_TYPE_GATHER_ITEM_FROM_MONSTER, "SN_CON_QSP_DAILY_01_1", 10, "NPC_CH_DAYMISSION", 1, 25, "ITEM_QSP_DAILY_01_1", "MOB_OA_REDEYEGHOST", 25, "MOB_OA_REDEYEGHOST_CLON", 25)
```

## Deliver item mission

```lua
LuaSetDeliverMissionData(QUESTID, 0, MISSION_TYPE_DELIVER_ITEM, "SN_CON_QNO_AR_006_1", "NPC_AR_FARMER3", 1, 1, "ITEM_QNO_AR_006_01", 1, "SN_TALK_QNO_AR_006_06")
```

This is the main validated "transport / deliver" family in local source.

## Daily quest helpers

```lua
LuaSetStartCodition(3, QSC_QUEST, QSC_LEVEL, QSC_MAX_LEVEL, 50, 41, 50)
LuaSetDailyQuest(1)
```

Daily quests often use:

- multi-city day mission NPCs
- `LuaInsertMissionCompleteNpcList`
- no achievement limit gate

## Job and trade helpers

```lua
LuaSetStartCodition(3, QSC_SYSTEM, QSC_QUEST, QSC_JOB_LEVEL, 1, 1)
LuaSetRaceStartCodition(QSC_RACE, COUNTRY_CHINA)
LuaSetJobTypeStartCondition(1, OBJ_JOBSTATE_HUNTER, 1)
LuaSetDivideType(6)
LuaSetFlagRewardInProgress(1)
```

These are the main helpers for job quest families.

## Kill player mission

```lua
LuaSetKillPlayerMissionData(QUESTID, 0, MISSION_TYPE_KILL_PLAYER, "SN_CON_QNO_SD_GU_008_1", 1, "NPC_SD_GUILD_AGENT2", 20, 3, MKP_LEVEL, MKP_JOB, MKP_REGION, -32752, 105, 1, OBJ_JOBSTATE_ROBBER)
```

This family proves region-scoped target filtering inside the mission itself through `MKP_REGION`.

## Talisman / fortress mission

```lua
LuaSetTalismanMissionData(QUESTID, 0, MISSION_TYPE_TALISMANCOLLECTION, "SN_CON_QNO_FW_BA1_001_1", "NPC_KT_MINISTER", "THEME_GOD_FLAME_BURNING_ABYSS", 1)
```

## Unique by event hook

Observed pattern:

```lua
LuaInsertQuestFunctionStringList(1, "UNIQUE_DEAD", "QNO_UNIQUE_DEAD_HANDLER")
LuaQuestSetStartHandler(QUESTID, "UNIQUE_DEAD", HANDLE_TYPE_QUEST, EVENT_UNIQUE_DEAD)
```

Use this lane when the source family already handles the unique through a custom hook rather than a direct `MONSTER_CLASS_UNIQUE` mission.

## Dependency helpers

Observed helper:

```lua
LuaInsertDependancyQuests(1, "QNO_SD_MA_015")
```

Use this to chain quest lines rather than hard-coding the gate elsewhere.

## Menu strings

Observed quest menu setup:

```lua
InsertQuestMenuStringList("NPC_START_CODE", 8,
    "BASIC_MENUSTRING_GREETING", "SN_NPC_START_CODE_QS",
    "BASIC_MENUSTRING_REQUEST_ACCEPT_QUEST", "SN_TALK_QNO_TEMPLATE_01",
    "BASIC_MENUSTRING_AT_ACCEPT", "SN_TALK_QNO_TEMPLATE_02",
    "BASIC_MENUSTRING_AT_DENY", "SN_TALK_QNO_TEMPLATE_03",
    "BASIC_MENUSTRING_NOT_ACHIEVED", "SN_TALK_QNO_TEMPLATE_04",
    "BASIC_MENUSTRING_ACHIEVED", "SN_TALK_QNO_TEMPLATE_05",
    "BASIC_MENUSTRING_ACHIEVED_NOW", "SN_TALK_QNO_TEMPLATE_06")
```

Common tokens observed:

- `BASIC_MENUSTRING_GREETING`
- `BASIC_MENUSTRING_REQUEST_ACCEPT_QUEST`
- `BASIC_MENUSTRING_AT_ACCEPT`
- `BASIC_MENUSTRING_AT_DENY`
- `BASIC_MENUSTRING_NOT_ACHIEVED`
- `BASIC_MENUSTRING_ACHIEVED`
- `BASIC_MENUSTRING_ACHIEVED_NOW`
- `BASIC_MENUSTRING_MIDDLE_ACHIEVED`
- `BASIC_MENUSTRING_ACHIEVED_INPROGRESS`
- `BASIC_MENUSTRING_NOT_ACHIEVED2`
- `BASIC_MENUSTRING_INVENTORY_FULL`

## Reward-related calls observed in quests

```lua
LuaSetMissionCompleteNum(0)
PAY_ITEM_METHOD_EXACT = 1
LuaSetAchievedItem(0, 64955062, 0, 14700, 0, 0)
LuaSetAchievedSkillPont(3600)
LuaSetAchievedPoint(500, "TEMPLE_ANUBIS")
```

Notes:

- `LuaSetAchievedSkillPont` is spelled exactly like that in the source.
- Some live quests keep rewards in Lua and also mirror them in `_RefQuestReward`.
- Do not assume reward ownership is single-layer.

## Coverage snapshot

Observed counts from local quest source:

- `MISSION_TYPE_GATHER_ITEM_FROM_MONSTER`: 553
- `MISSION_TYPE_KILL_MONSTER`: 522
- `MISSION_TYPE_DELIVER_ITEM`: 252
- `MISSION_TYPE_DIALOG`: 170
- `MISSION_TYPE_KILL_PLAYER`: 9
- `MISSION_TYPE_TALISMANCOLLECTION`: 4

## Not yet validated in local source

- `MISSION_TYPE_GATHER_ITEM_FROM_NPC`
- `MISSION_TYPE_GATHER_ITEM_FROM_FIELD`
- `MISSION_TYPE_ESCORT_NPC`
- `MISSION_TYPE_CATCH_MONSTER`
- `MISSION_TYPE_DIFFERENT_QUEST_CLEAR`
- `MISSION_TYPE_CHANGE_ITEM`
- `MISSION_TYPE_TIME_CHECK`

If a user requests one of these, mark it as engine-defined but locally unproven until a real example is found.
