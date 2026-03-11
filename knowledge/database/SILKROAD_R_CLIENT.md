# SILKROAD_R_CLIENT

## Role

`SILKROAD_R_CLIENT` is the client-facing reference database for ingame names and content metadata.

Use it when a query or tool needs readable names instead of only internal ids or code names.

## Main use cases

- resolve item names shown to players
- resolve quest names and quest-related client text
- resolve interface strings and client labels
- resolve other gameplay references exposed by the client

## Practical rule

If a result from `SILKROAD_R_SHARD` or `SILKROAD_R_SYSTEMS` only gives:

- `ItemID`
- `RefObjID`
- `CodeName128`
- string ids

then prefer joining or mapping against `SILKROAD_R_CLIENT` to produce player-readable output.

## Validated bridge for item names

The stable bridge already validated in code is:

- `SILKROAD_R_SHARD.dbo._Items.RefItemID`
- `SILKROAD_R_SHARD.dbo._RefObjCommon.ID`
- `SILKROAD_R_SHARD.dbo._RefObjCommon.NameStrID128`

`NameStrID128` is the key that should be resolved against client-facing text data to obtain the ingame item name.

This was validated from project code in [ItemInfo.cs](/E:/ISROR_Tools/MOSRO-Manager/Logic/Utility/ItemInfo.cs), where item display names are derived from `NameStrID128`.

## Validation status

Confirmed:

- `SILKROAD_R_CLIENT` is the canonical source for ingame display names and client references
- `NameStrID128` is the bridge key for readable item names
- the item text table is `SILKROAD_R_CLIENT.dbo._TextData_Object`
- `_TextData_Object` contains `NameStrID128` plus language columns such as `ES` and `EN`
- the client-side collation of `_TextData_Object.NameStrID128` is `Japanese_CI_AS`
- the client-side collations of `_TextData_Object.ES` and `_TextData_Object.EN` are `Japanese_CI_AS`
- the shard-side collation of `_RefObjCommon.NameStrID128` is `Korean_Wansung_CI_AS`

## Query design guidance

- use `SILKROAD_R_SHARD` for runtime state
- use `SILKROAD_R_SYSTEMS` for custom systems and configs
- use `SILKROAD_R_CLIENT` for display names and client references
- use `VanGuard` for runtime hooks, online state and enforcement actions

## Collation note

Queries that join client text data with shard or system tables can fail with SQL Server collation conflicts.

Known example:

`Cannot resolve the collation conflict between "Korean_Wansung_CI_AS" and "SQL_Latin1_General_CP1_CI_AS" in the equal to operation.`

Default fix:

```sql
ON clientText.NameStrID128 COLLATE Korean_Wansung_CI_AS = shardObj.NameStrID128
```

When future queries compare string keys such as `NameStrID128`, `CodeName128` or similar columns across databases, consider explicit `COLLATE` early instead of waiting for runtime errors.

## Examples

- inventory reports with real item names
- admin reports with quest names instead of raw ids
- event dashboards with readable boss, mob or interface labels
- tooling that exports readable game data for staff

## Status

Confirmed by user as an existing project database and should be treated as canonical knowledge for future SQL work.
