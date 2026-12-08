---
name: silkroad-enum-reference
description: Referencia especializada para enums, flags, error codes y estructuras ligeras de Silkroad Online. Úsalo cuando el usuario pregunte por valores como ChatType, LoginErrorCode, EquipmentSlot, PartyUpdateType, SiegeUpdateType, BArena*, CAS*, flags de skill o estados de entidad documentados en SilkroadDoc.wiki.
---

# Silkroad Enum Reference

Usa este skill cuando la tarea sea decodificar valores, flags o resultados.

## Qué cubre

- Error codes y result enums
- Flags y bitmasks
- Tipos de entidad, party, guild, siege, consignment, chat y jobs
- Estructuras ligeras de apoyo para gameplay y cliente

## Flujo recomendado

1. Abre [references/index.md](references/index.md) para ubicar la familia.
2. Si el usuario trae un valor numérico, encuentra primero el archivo `*Type`, `*Flag` o `*ErrorCode` correspondiente.
3. Si el enum aparece dentro de un paquete, cruza con `silkroad-packet-reference`.
4. Si el enum describe un asset o recurso, cruza con `joymax-file-format-reference`.

## Consejo

Cuando una respuesta dependa de varios flags, explica si el valor es combinable por bitmask o si representa una sola constante.
