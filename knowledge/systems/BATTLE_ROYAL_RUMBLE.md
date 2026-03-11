# Battle Royal Rumble

## Purpose

Evento tipo WWE Royal Rumble:

- registro abierto
- entran 2 al inicio
- cada minuto entra otro
- eliminaciones por kill, muerte o disconnect
- gana el último vivo

## Core objects

- `scripts/sql/battle_royal_event_schema.sql`
- `scripts/sql/battle_royal_event_procs.sql`
- `scripts/sql/battle_royal_event_vanguard_hooks.sql`
- `server/services/battleRoyalAutomationService.js`

## Key ideas

- el orden de entrada se randomiza al cerrar el registro
- si el ring queda sin suficientes activos y aún hay cola, se acelera el refill
- se bloquea teleport durante el evento
- se calcula top 3 y rewards configurables
- permite registro opcional por `RegistrationEventID`

## Practical note

Las coordenadas del ring son el punto operativo más sensible. Sin coordenadas reales, el evento se cancela.
