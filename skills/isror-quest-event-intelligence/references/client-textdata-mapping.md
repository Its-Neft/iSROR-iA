# Client Textdata Mapping

Use this file when a quest must be carried from server logic into client-readable textdata.

## Core SQL to client mapping

| Layer | Table / source | Main purpose | Notes |
| --- | --- | --- | --- |
| Quest header | `_RefQuest` | Base quest metadata | Exported to quest textdata |
| Reward header | `_RefQuestReward` | Reward display and DB-side reward metadata | Export entry exists in `SR_Db2Media` |
| Reward items | `_RefQuestRewardItems` | Item reward and optional choice data | Export entry exists in `SR_Db2Media` |
| Quest name / pay / condition strings | `[_TextQuest_Speech&Name]` | `SN_QNO_*`, `SN_PAY_*`, `SN_CON_*` | No default exporter found for this table |
| Talk strings | `_TextQuest_QuestString` | `SN_TALK_*` | No default exporter found for this table |
| Other strings | `_TextQuest_OtherString` | `SN_PAYCON_*`, `SN_NN_*`, `SN_NC_*` | No default exporter found for this table |

## Observed string routing

Use these prefixes consistently:

- `SN_QNO_*`
  - quest name
- `SN_PAY_*`
  - payment or reward title string
- `SN_CON_*`
  - mission condition string
- `SN_TALK_*`
  - NPC talk flow
- `SN_PAYCON_*`
  - payment condition or related completion string
- `SN_NN_*`
  - notice NPC string
- `SN_NC_*`
  - notice condition string

## SR_Db2Media status in this repo

Confirmed paths:

- `tools\SR_Db2Media-bin\Settings.json`
- `tools\SR_Db2Media-master\SR_Db2Media\Settings.cs`

Confirmed export entries exist for:

- `_RefQuest`
- `_RefQuestReward`
- `_RefQuestRewardItems`

Observed limitation:

- export entries for `[_TextQuest_Speech&Name]`, `_TextQuest_QuestString` and `_TextQuest_OtherString` were not found in the current default setup

## Practical meaning

If a quest must be portable to the client:

- server Lua alone is not enough
- `_RefQuest` and rewards alone are not enough
- quest text strings still need an explicit client export strategy

## Extra textdata files that may also matter

Depending on the quest family, also verify:

- `questcontentsdata.txt`
- `worldmapguidedata.txt`
- `itemdata_*.txt`

These are more likely when:

- the quest introduces a quest item
- the quest uses a special world map guide
- the quest follows an inventory expansion or special client guidance pattern
