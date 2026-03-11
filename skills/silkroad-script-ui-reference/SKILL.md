---
name: silkroad-script-ui-reference
description: Referencia especializada para scripting y markup del cliente de Silkroad Online. Úsalo cuando el usuario pregunte por LUA de NPC/eventos, SML2/PML, tags de diálogo, comandos S_* de escena, cámaras, efectos, textboxes o scripts de interfaz documentados en SilkroadDoc.wiki.
---

# Silkroad Script and UI Reference

Usa este skill para lógica de NPC, diálogos, UI markup y secuencias del cliente.

## Qué cubre

- API LUA para quests, eventos y NPCs
- SML2 / PML y tags de texto
- Comandos `S_*` de escena, cámara, objetos, efectos, texto y teleport
- Scripts auxiliares como `CScript`, `Process` y recursos de interfaz

## Flujo recomendado

1. Abre [references/index.md](references/index.md) y elige el grupo correcto: LUA, SML2/PML o `S_*`.
2. Si el usuario necesita una UI o diálogo, empieza por `SML2.md`, `PML_TAG.md` y `PML_TAG_COMMAND.md`.
3. Si necesita lógica de quest/NPC, abre `LUA.md`.
4. Si está reproduciendo una escena o cinematic, localiza el comando `S_*` específico.
5. Advierte cuando un tag o estilo tenga comportamiento problemático en vSRO 188.

## Cuándo no usarlo

- Para opcodes de red, usa `silkroad-packet-reference`.
- Para formatos binarios de assets, usa `joymax-file-format-reference`.
