# Job Guard Trade

## Purpose

Sistema SQL + VanGuard para limitar abuso multiaccount en `job trade`, generar scoring de riesgo, bloquear equip/register y enviar alertas a Discord.

## Core objects

- `scripts/sql/job_guard_trade_system.sql`
- `scripts/sql/job_guard_trade_realtime_core.sql`
- `scripts/sql/job_guard_trade_mode_conservative.sql`
- `scripts/sql/job_guard_trade_mode_aggressive.sql`
- `server/services/jobGuardDiscordService.js`

## Key ideas

- usa `HWID`, `IP` y subred para detectar clusters sospechosos
- separa modo conservador y agresivo
- permite bloquear equip del suit y registro de job
- usa cola SQL para relay a Discord

## Practical note

SQL solo no garantiza anti spoof perfecto. Funciona mejor combinado con validaciones previas en launcher, gameserver o VanGuard.
