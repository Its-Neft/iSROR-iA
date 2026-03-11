# Known Databases And Links

## Core databases

- `SILKROAD_R_SHARD`: personajes, objetos, kills y referencias de gameplay runtime
- `SILKROAD_R_CLIENT`: nombres ingame, referencias del cliente, textos, interfaz, quest y metadata visible al jugador
- `SILKROAD_R_SYSTEMS`: sistemas custom, configuraciones, seguridad y eventos
- `SILKROAD_R_ACCOUNT`: cuentas y usuarios
- `VanGuard`: hooks de gameserver y shardmanager, estado online y comandos runtime

## Frequently used tables and views

- `VanGuard.dbo._GameServerOnlinePlayerStatus`
- `VanGuard.dbo._GameServerMatching_Register_Participants`
- `SILKROAD_R_SHARD.dbo._Char`
- `SILKROAD_R_SHARD.dbo._CharUniqueKill`
- `SILKROAD_R_SYSTEMS.dbo._RefVIPSystem`
- `SILKROAD_R_SYSTEMS.dbo._RefUniqEvent`

## Notes

- `VanGuard.dbo._GameServerOnlinePlayerStatus` is a strong source for online state, `HWID`, `IP`, `Region`, `WorldID` and activity flags.
- `SILKROAD_R_CLIENT` should be the default source when a query needs player-readable item names, quest names, interface strings or other client-facing labels.
- If a query from `SILKROAD_R_SHARD` only returns `ItemID`, `RefObjID`, `CodeName128` or text ids, enrich it with `SILKROAD_R_CLIENT`.
- For item names, the validated bridge is `_Items.RefItemID -> _RefObjCommon.ID -> _RefObjCommon.NameStrID128`, then map `NameStrID128` into client text data.
- The validated item text table is `SILKROAD_R_CLIENT.dbo._TextData_Object`, using `NameStrID128` and language columns such as `ES` and `EN`.
- Cross-database joins may fail with collation conflicts, especially between `Korean_Wansung_CI_AS` and `SQL_Latin1_General_CP1_CI_AS`.
- Safe pattern example: `ON itemobj.NameStrID128 COLLATE Korean_Wansung_CI_AS = co.NameStrID128`
- In this environment, `_TextData_Object.NameStrID128` is `Japanese_CI_AS` and `_RefObjCommon.NameStrID128` is `Korean_Wansung_CI_AS`.
- For unique kill detection, `SILKROAD_R_SHARD.dbo._CharUniqueKill` has been a practical signal without replacing heavily customized hooks.
