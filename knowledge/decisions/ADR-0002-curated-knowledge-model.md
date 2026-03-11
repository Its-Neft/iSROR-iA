# ADR-0002 Curated Knowledge Model

## Status

Accepted

## Context

Se quería que los agentes “aprendieran más”, pero una memoria sin curación termina acumulando ruido, datos temporales y decisiones contradictorias.

## Decision

Usar un modelo curado:

- conocimiento estable en archivos canónicos
- descubrimientos nuevos en `sessions/`
- decisiones técnicas en `decisions/`
- exclusión explícita de secretos y datos volátiles sensibles

## Consequences

- mejor calidad del conocimiento
- menos contaminación de contexto
- más facilidad para revisar y corregir

## References

- `knowledge/README.md`
- `knowledge/operations/WORKING_PROTOCOL.md`
