# ADR-0001 ISROR Command Center

## Status

Accepted

## Context

Existían múltiples agentes y skills ISROR, pero estaban dispersos y con poca memoria práctica compartida.

## Decision

Crear una skill maestra ligera que:

- enrute por dominios
- consulte una base de conocimiento del repo
- capture aprendizajes de sesión
- promueva conocimiento estable a archivos canónicos

## Consequences

- mejora la consistencia entre tareas
- reduce trabajo repetido
- evita una megaskill difícil de mantener

## References

- `.claude/skills/isror-command-center/SKILL.md`
- `knowledge/README.md`
