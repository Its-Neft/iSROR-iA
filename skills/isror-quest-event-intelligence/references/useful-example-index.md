# Useful Example Index

Use this file as the first stop when you need a real quest or event family to copy.

Source root:

- `C:\Users\Darwin Paulino\Desktop\Libre!\Quests_SroR`
- `C:\Users\Darwin Paulino\Desktop\Libre!\EternityQuests\Quest`

## Standard quest families

- Dialogue quest
  - `Quest\@SN_QNO_AR_001.lua`
  - shows `LuaSetDialLogMissionData`
- Delivery quest
  - `Quest\@SN_QNO_AR_006.lua`
  - shows `LuaSetDeliverMissionData`
- Kill quest
  - `Quest\@SN_QNO_AR_010.lua`
  - shows `LuaSetMissionData_EX`
- Collect item from monster
  - `Quest\@SN_QNO_AR_011.lua`
  - shows `LuaSetCollectionItemMissionData`
- Mixed normal and champion kill
  - `Quest\@SN_QNO_AM_FERRY1_1.lua`
  - shows class-based `LuaSetMissionData_EX`
- Unique kill
  - `Quest\@SN_QNO_SD_MA_016.lua`
  - shows `MONSTER_CLASS_UNIQUE`
- Unique kill via hook
  - `Quest\@SN_QNO_SD_MA_029.lua`
  - shows `EVENT_UNIQUE_DEAD`
- Daily collect quest
  - `Quest\@SN_QSP_DAILY_01_CH.lua`
  - shows `LuaSetDailyQuest`
- Job / hunter quest
  - `Quest\@SN_QNO_TRADE_HUNTER_A_001.lua`
  - shows `LuaSetJobTypeStartCondition`
- Kill-player quest
  - `Quest\@SN_QNO_SD_GU_008.lua`
  - shows `LuaSetKillPlayerMissionData`
- Talisman / fortress quest
  - `Quest\@SN_QNO_FW_BA1_001.lua`
  - shows `LuaSetTalismanMissionData`

## Event and scripted conversation families

- Basic trade event
  - `Event\@SN_QEV_CH_EVENT_TRADE.lua`
- Inventory and item exchange event
  - `Event\@SN_QEV_CH_EVENT_MAGIC_STONE.lua`
- Gift box event with inventory checks
  - `Event\@SN_QEV_CH_EVENT_KISAENG_GIFTBOX_2015.lua`

## Eternity quest pack families

- Real-time collect quest
  - `@SN_QNO_ETERNITY_DAILY_1.lua`
  - shows `LuaSetRealTime()` + multi-row `LuaSetCollectionItemMissionData(...)`
- Real-time unique quest
  - `@SN_QNO_ETERNITY_FGW_1.lua`
  - shows `LuaSetRealTime()` + `LuaSetMissionData(...)` + `MONSTER_CLASS_UNIQUE`
- Exact reward bundle with direct item code names
  - `@SN_QNO_ETERNITY_JOB_1.lua`
  - shows `LuaSetAchievedItem(...)` with alternating `CodeName128, count` pairs
- Compact collect + exact reward
  - `@SN_QNO_ETERNITY_HWT_1.lua`
  - shows small `LuaSetCollectionItemMissionData(...)` plus a compact `LuaSetAchievedItem(...)`

Reference summary:

- `knowledge/quests/ETERNITY_QUEST_PACK_NOTES.md`

## Good templates to copy from this skill

- `assets/templates/quest-dialog-basic.lua`
- `assets/templates/quest-kill-multi.lua`
- `assets/templates/quest-collect-item.lua`
- `assets/templates/quest-deliver-basic.lua`
- `assets/templates/quest-unique-kill.lua`
- `assets/templates/quest-job-hunter.lua`
- `assets/templates/quest-daily-collect.lua`
- `assets/templates/quest-kill-player-job.lua`
- `assets/templates/event-conversation-reward.lua`
- `assets/templates/event-inventory-exchange.lua`

## Families still missing a proven local example

- gather item from NPC
- gather item from field
- escort NPC
- catch monster
- different quest clear
- change item
- time check

If one of these is requested, search for a local source example before presenting a final implementation as production-ready.
