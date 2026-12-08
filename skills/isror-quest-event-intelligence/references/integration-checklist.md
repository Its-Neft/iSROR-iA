# Integration Checklist

Use this checklist when turning a quest or event design into a production package for ISROT.

## 1. Confirm object code names

Verify all of these before writing the final script:

- start NPC code
- mission NPC code
- monster code names
- item code names
- quest code name and file name

## 2. Decide the lane first

Choose the simplest proven lane:

- quest lane for `MISSION_TYPE_*` families
- event lane for scripted menu and inventory exchange behavior

Do not force event-style item exchange logic into a normal quest if the live source family already uses `QEV_*`.

## 3. Match repo naming style

- file: `@SN_QNO_*.lua` or `@SN_QEV_*.lua`
- function: `QNO_*` or `QEV_*`
- condition strings: `SN_CON_*`
- dialogue strings: `SN_TALK_*`
- NPC greeting strings: `SN_NPC_*_QS`

## 4. Register the script

For quests:

- add the quest to `@Questlist.lua`
- keep file name and quest code aligned

For events:

- add the event to `@Eventlist.lua`
- keep event code aligned with the Lua function name

## 5. Prepare string inventory

At minimum, track these string ids:

- quest name string
- pay string
- greeting string per NPC
- accept / deny strings
- not achieved strings
- achieved strings
- condition strings per mission
- pay / completion strings when the quest family uses them

## 6. Decide reward ownership

Do not assume there is only one reward owner.

Validated reality:

- many quests grant rewards in Lua
- many quests also reflect reward data in `_RefQuestReward`
- item choices can live in `_RefQuestRewardItems`

Safe rule:

- if the chosen family mirrors runtime rewards in DB, keep Lua and DB synchronized
- only use one layer alone when that is clearly intentional for the target server

## 7. Database and client follow-up

When the quest is DB-backed, verify at least:

- `_RefQuest`
- `_RefQuestReward`
- `_RefQuestRewardItems` when the quest gives items or optional rewards
- client string tables in `SILKROAD_R_CLIENT`
- any supporting item, NPC or monster rows needed by the quest

## 8. Client textdata follow-up

If the feature must reach the game client, validate:

- `questdata.txt`
- `refqusetreward.txt`
- `refquestrewarditems.txt`
- any required export path for the `_TextQuest_*` tables
- any supporting `questcontentsdata.txt`, `worldmapguidedata.txt` or `itemdata_*.txt` work

Known gap:

- current `SR_Db2Media` setup in this repo has observed support for `_RefQuest` and reward tables
- `_TextQuest_*` export was not found configured by default

## 9. Active-source safety check

Before compiling or shipping:

- identify the active quest source bundle
- identify the active DB source of truth
- verify that source and DB are not drifted beyond the family you are editing

Observed on 2026-03-21:

- source quest count and `_RefQuest` count were not 1:1

## 10. Final validation pass

Before shipping, confirm:

- no typo drift between file name, function name and quest code
- menu string counts match the number of string pairs passed
- mission count matches `LuaSetMissionDataSize`
- NPC counts match `LuaQuestInsertNpc` or `LuaInsertNpc`
- start NPC and completion NPC are both reachable in the game flow
- unvalidated enums are called out as unvalidated
- community-only patterns are labeled as such in the handoff
