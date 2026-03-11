---
name: jmxpack-format-reference
description: Referencia especializada para analizar, explicar y usar la estructura binaria del formato JMXPACK/PK2 de JoyMax en archivos de Silkroad Online. Úsalo cuando el usuario pregunte por headers, bloques, entries, offsets, chains o patrones ImHex de PK2/JMXPACK.
---

# JMXPACK Format Reference

Usa este skill cuando la tarea trate del formato binario `JMXPACK` o `.pk2`.

## Qué cubre

- Header del archivo y campos de validación
- Estructura de bloques y entries
- Significado de `Position`, `Size` y `NextChain`
- Tipos de entry (`empty`, `folder`, `file`)
- Patrón `ImHex` para inspección binaria

## Flujo recomendado

1. Si el usuario pide una explicación general, resume primero la estructura completa: header, bloque raíz y entries.
2. Si pide offsets o parsing, consulta [references/jmxpack.md](references/jmxpack.md).
3. Si pide validación o debugging de un parser PK2, cruza esta referencia con el skill `pk2-parser-expert`.
4. Si el usuario está inspeccionando binarios manualmente, ofrece el patrón `ImHex`.

## Referencia

- Lee [references/jmxpack.md](references/jmxpack.md) cuando necesites los tamaños exactos de campos o el patrón de ejemplo.
