# Source Repo Map

Source analyzed for this skill:

- `C:\Users\Darwin Paulino\Desktop\Libre!\Quests_SroR`

## Top-level layout

- `@Define.lua`
  - common constants for quest conditions, mission types, dialogue flow, job state and helper enums
- `@Questlist.lua`
  - global registration list for quest scripts
- `@Eventlist.lua`
  - global registration list for event scripts
- `Quest\`
  - quest Lua files, typically named like `@SN_QNO_AR_001.lua`
- `Event\`
  - event Lua files, typically named like `@SN_QEV_CH_EVENT_TRADE.lua`
- `Default_Quests\`
  - decompiled default quest material
- `Compiler.bat`, `lua.exe`, `luac.exe`, `lua53.dll`
  - toolchain bundled with the repo

Related client export tools present in this repo:

- `tools\SR_Db2Media-bin\Settings.json`
- `tools\SR_Db2Media-master\SR_Db2Media\Settings.cs`

## Observed naming conventions

- quest file name: `@SN_QNO_*.lua`
- quest function name inside file: `QNO_*`
- event file name: `@SN_QEV_*.lua`
- event function name inside file: `QEV_*`

Example:

- file: `Quest\@SN_QNO_AR_001.lua`
- function: `function QNO_AR_001()`

## Observed registration patterns

Quest registration comes from `@Questlist.lua` using the quest code and Lua file name.

Event registration comes from `@Eventlist.lua` using `LuaInsertEvent(TYPE_ID, "Event.sct", "QEV_...")`.

## Coverage snapshot

Observed on 2026-03-21:

- quest Lua files: 1293
- local `_RefQuest` rows with `Service = 1`: 1234
- local `_RefQuestReward` distinct quest code names with `Service = 1`: 1258

Implication:

- source and DB are close enough to learn from together
- source and DB are not perfectly 1:1
- always verify the active quest family in both places before bulk changes

## Observed family counts

- `MISSION_TYPE_GATHER_ITEM_FROM_MONSTER`: 553
- `MISSION_TYPE_KILL_MONSTER`: 522
- `MISSION_TYPE_DELIVER_ITEM`: 252
- `MISSION_TYPE_DIALOG`: 170
- `MISSION_TYPE_KILL_PLAYER`: 9
- `MISSION_TYPE_TALISMANCOLLECTION`: 4

## Verified real source examples

- dialogue quest: `Quest\@SN_QNO_AR_001.lua`
- kill quest: `Quest\@SN_QNO_AR_010.lua`
- collect-from-monster quest: `Quest\@SN_QNO_AR_011.lua`
- delivery quest: `Quest\@SN_QNO_AR_006.lua`
- mixed champion kill quest with rewards: `Quest\@SN_QNO_AM_FERRY1_1.lua`
- unique kill quest: `Quest\@SN_QNO_SD_MA_016.lua`
- unique hook quest: `Quest\@SN_QNO_SD_MA_029.lua`
- daily quest: `Quest\@SN_QSP_DAILY_01_CH.lua`
- job / trade quest: `Quest\@SN_QNO_TRADE_HUNTER_A_001.lua`
- kill-player quest: `Quest\@SN_QNO_SD_GU_008.lua`
- talisman quest: `Quest\@SN_QNO_FW_BA1_001.lua`
- event with menu and reward logic: `Event\@SN_QEV_CH_EVENT_TRADE.lua`
- event with inventory checks: `Event\@SN_QEV_CH_EVENT_MAGIC_STONE.lua`

## Important constants confirmed in @Define.lua

- condition groups: `QSC_LEVEL`, `QSC_QUEST`, `QSC_ITEM`, `QSC_TIME`, `QSC_REGION`, `QSC_RACE`, `QSC_SEX`, `QSC_SYSTEM`, `QSC_QUALIFICATION`, `QSC_ORDER`, `QSC_CHARACTER`, `QSC_MULTI_JOB_TYPE_CHECK`, `QSC_ORDER_REALTIME`, `QSC_JOB_LEVEL`, `QSC_MAX_LEVEL`, `QSC_DAILY`
- mission types: `MISSION_TYPE_GATHER_ITEM_FROM_MONSTER`, `MISSION_TYPE_KILL_MONSTER`, `MISSION_TYPE_DELIVER_ITEM`, `MISSION_TYPE_GATHER_ITEM_FROM_NPC`, `MISSION_TYPE_GATHER_ITEM_FROM_FIELD`, `MISSION_TYPE_DIALOG`, `MISSION_TYPE_ESCORT_NPC`, `MISSION_TYPE_CATCH_MONSTER`, `MISSION_TYPE_DIFFERENT_QUEST_CLEAR`, `MISSION_TYPE_CHANGE_ITEM`, `MISSION_TYPE_TIME_CHECK`, `MISSION_TYPE_KILL_PLAYER`, `MISSION_TYPE_TALISMANCOLLECTION`
- conversation helpers: `CONVERSATION_START`, `CONVERSATION_TERMINATE`, `CONVERSATION_RESPONSE`, `TALK_RESPONSE_LIST_BASE`, `CUR_PAGE_01` through `CUR_PAGE_08`
- quest status values: `QUEST_STATUS_ACHIEVING`, `QUEST_STATUS_ACHIEVED_BUT_NOT_PAYED`, `QUEST_STATUS_ACHIEVED`, `QUEST_STATUS_NODATA`, `QUEST_STATUS_ACHIEVED_ONLYFOR_SERVER`, `QUEST_STATUS_LOCKED_BY_ABORT`, `QUEST_STATUS_ACHIEVING_KILL_MONSTER`, `QUEST_STATUS_ACHIEVED_KILL_MONSTER`
- monster classes: `MONSTER_CLASS_NORMAL`, `MONSTER_CLASS_CHAMPION`, `MONSTER_CLASS_UNIQUE`, `MONSTER_CLASS_GIANT`
- kill-player filters: `MKP_LEVEL`, `MKP_JOB`, `MKP_REGION`
- job states: `OBJ_JOBSTATE_TRADER`, `OBJ_JOBSTATE_ROBBER`, `OBJ_JOBSTATE_HUNTER`, `OBJ_JOBSTATE_NEUTRAL`
- event unique hook: `EVENT_UNIQUE_DEAD`

## Known local gaps

These are defined in `@Define.lua` but do not yet have a confirmed live local quest example in this knowledge pack:

- `MISSION_TYPE_GATHER_ITEM_FROM_NPC`
- `MISSION_TYPE_GATHER_ITEM_FROM_FIELD`
- `MISSION_TYPE_ESCORT_NPC`
- `MISSION_TYPE_CATCH_MONSTER`
- `MISSION_TYPE_DIFFERENT_QUEST_CLEAR`
- `MISSION_TYPE_CHANGE_ITEM`
- `MISSION_TYPE_TIME_CHECK`
