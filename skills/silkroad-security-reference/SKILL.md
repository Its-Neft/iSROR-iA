---
name: silkroad-security-reference
description: Referencia especializada para seguridad, cifrado y validación en Silkroad Online. Úsalo cuando el usuario pregunte por Blowfish, handshakes seguros, checksums, PK2 encryption, validación de paquetes, mitigación de exploits o contenido documentado en SilkroadDoc.wiki/Silkroad-Security.md.
---

# Silkroad Security Reference

Usa este skill para tareas de hardening, revisión de cifrado y validación defensiva.

## Qué cubre

- Cifrado de paquetes y sesión
- Seguridad de PK2 y validación de checksums
- Vectores comunes de exploit
- Estrategias de validación de paquetes
- Buenas prácticas de sesión, hashing y rate limiting

## Flujo recomendado

1. Abre [references/index.md](references/index.md) como mapa rápido.
2. Si la pregunta es de cifrado o PK2, consulta el bloque correspondiente en `Silkroad-Security.md`.
3. Si la pregunta es de exploit o packet validation, cruza con `silkroad-packet-reference`.
4. Si la pregunta incluye structs de PK2 o parsing, cruza con `jmxpack-format-reference`.

## Consejo

Separa siempre lo documentado por la wiki de cualquier mejora moderna que estés recomendando; deja claro qué parte describe el comportamiento original del cliente/servidor y qué parte es una recomendación actual.
