---
name: silkroad-packet-reference
description: Referencia especializada para analizar paquetes y opcodes de Silkroad Online. Úsalo cuando el usuario pregunte por gateway, agent, global, framework, handshake, certification, patching, relay, packet flow o payloads documentados en SilkroadDoc.wiki.
---

# Silkroad Packet Reference

Usa este skill para tareas de protocolo y análisis de tráfico.

## Qué cubre

- Tipos de mensaje y familias de opcode
- Gateway, global y agent packets
- Framework, certification, relay y patch packets
- Flujos de login, shard list, descarga y handshakes
- Documentación por opcode individual

## Flujo recomendado

1. Empieza por [references/index.md](references/index.md) para ubicar la familia correcta.
2. Si el usuario pregunta por un opcode concreto, abre el archivo exacto listado en el índice.
3. Si la duda es de flujo, revisa primero `Packets.md`, `Gateway-packets.md`, `Agent-packets.md`, `Global-packets.md` o `Download-packets.md`.
4. Si el paquete es de agent/gameplay, cruza la respuesta con `silkroad-enum-reference` cuando aparezcan flags o error codes.

## Cuándo no usarlo

- Si la pregunta es sobre formatos binarios `.pk2`, `.bms`, `.nvm` o similares, usa `joymax-file-format-reference`.
- Si la pregunta es sobre SML2, LUA o comandos `S_*`, usa `silkroad-script-ui-reference`.
