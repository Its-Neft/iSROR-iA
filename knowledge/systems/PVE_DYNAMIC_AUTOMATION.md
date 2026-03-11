# Dynamic PVE Automation

## Purpose

Sistema para eventos PVE dinámicos con spawn automático de uniques o mobs según actividad del shard.

## Core objects

- `scripts/sql/pve_dynamic_event_schema.sql`
- `scripts/sql/pve_dynamic_event_procs.sql`
- `scripts/sql/pve_dynamic_event_vanguard_hooks.sql`
- `server/services/pveAutomationService.js`

## Key ideas

- snapshots de actividad desde `VanGuard.dbo._GameServerOnlinePlayerStatus`
- banda `LOW`, `MEDIUM`, `HIGH`
- horarios aleatorios en ventana configurable
- locks por `HWID` para que un solo personaje por hardware pegue al evento
- cola SQL para Discord

## Practical note

Para uniques, se prefirió polling sobre `_CharUniqueKill` en lugar de sobreescribir `_ShardManagerOnUniqueKilled`.
