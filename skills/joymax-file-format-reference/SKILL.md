---
name: joymax-file-format-reference
description: Referencia especializada para formatos binarios y de recursos de Joymax/Silkroad Online. Úsalo cuando el usuario pregunte por JMXPACK, JMXV*, PK2, mapas, meshes, materiales, texturas, navegación, resource files o formatos listados en SilkroadDoc.wiki/Formats.md.
---

# Joymax File Format Reference

Usa este skill para inspección de formatos del motor BS y assets del cliente.

## Qué cubre

- Contenedor `JMXPACK` / `PK2`
- Formatos `JMXV*` y `AINavData`
- Mapas, meshes, materiales, texturas, partículas y skeletons
- Archivos de configuración y opciones del cliente
- Relaciones entre formatos y pipeline de carga

## Flujo recomendado

1. Abre [references/index.md](references/index.md) para ubicar el formato por extensión o prefijo.
2. Si la pregunta es por offsets, structs o campos binarios, abre el archivo del formato exacto.
3. Si la tarea mezcla varios formatos, empieza por `Formats.md` y luego sigue las dependencias del índice.
4. Si la tarea es solo PK2/JMXPACK, también puedes apoyarte en `jmxpack-format-reference` y `pk2-parser-expert`.

## Cuándo no usarlo

- Si la pregunta es de opcodes o tráfico de red, usa `silkroad-packet-reference`.
- Si es de SML2/LUA o comandos de escena, usa `silkroad-script-ui-reference`.
