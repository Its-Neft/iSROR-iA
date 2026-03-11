# ISROR Knowledge Base

Base de conocimiento viva para el proyecto `ISROR_Tools`.

## Objetivo

Guardar conocimiento util y reutilizable para que cada nueva tarea empiece desde un contexto mejor.

## Modelo

- `conocimiento estable`: va a archivos canonicos en `systems/`, `vanguard/`, `database/`, `operations/`, `security/`
- `conocimiento de sesion`: va a `sessions/`
- `decisiones tecnicas`: van a `decisions/`
- `plantillas`: viven en `templates/`

## Reglas

- Guarda hechos, no ruido.
- No guardes secretos, passwords, tokens o credenciales.
- No guardes valores temporales que cambian seguido si es mejor leerlos desde la BD.
- Promueve a canónico solo lo que ya fue validado o usado varias veces.

## Flujo recomendado

1. Investigar y resolver la tarea.
2. Guardar hallazgos de sesión si aparece conocimiento nuevo.
3. Promover a un archivo canónico si el hallazgo es estable.
4. Regenerar el índice.

## Comandos útiles

```bash
node scripts/knowledge/new-entry.js session "session title"
node scripts/knowledge/new-entry.js decision "decision title"
node scripts/knowledge/new-entry.js system "system title"
node scripts/knowledge/rebuild-index.js
```
