# VanGuard Hook Map

## Runtime hooks confirmed in this project

- `_ShardManagerSendNotice`
- `_ShardManagerTeleportPlayer`
- `_ShardManagerTeleportPlayerToTown`
- `_ShardManagerDisconnectPlayer`
- `_ShardManagerDisconnectPlayerByJID`
- `_ShardManagerAddItem`
- `_ShardManagerSendLogOrChatMessage`
- `_ShardManagerEventSuit_AssignRedTeam`
- `_ShardManagerEventSuit_AssignBlueTeam`
- `_ShardManagerEventSuit_Remove`
- `_ShardManagerEventTeam_Add`
- `_ShardManagerEventTeam_Delete`
- `_ShardManagerSpawnObjectByKey`
- `_ShardManagerSpawnObjectRemoveByKey`
- `_GameServerOnKill`
- `_GameServerOnPlayerDie`
- `_GameServerControlTeleport`
- `_GameServerControlMonsters`
- `_GameServerOnMonsterKilled`
- `_GameServerOnRegisterEvent`
- `_GameServerIsUserRegisteredAtEvent`
- `_ShardManagerOnPlayerDisconnect`

## Important custom behaviors already present

- `_GameServerControlTeleport` ya delega a `_RefControlTeleport` y deshabilita pets por región/mundo.
- `_GameServerOnPlayerDie` ya empuja un comando a `_GUICommands`.
- `_ShardManagerOnPlayerDisconnect` ya refresca web keys, baja el estado online y limpia registros PvP previos.
- `_ShardManagerOnUniqueKilled` está muy customizado y conviene no sobrescribirlo sin una razón fuerte.

## Design rule

Cuando sea posible:

- extender hooks existentes
- preservar side effects ya implementados
- evitar reemplazar procedures muy customizados si existe otra señal más segura
