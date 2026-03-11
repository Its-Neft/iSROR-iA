# Database Knowledge

Aquí se guarda conocimiento estable sobre:

- bases de datos del shard
- tablas clave
- joins frecuentes
- patterns SQL reutilizables
- rarezas del esquema

Usa esta carpeta para conocimiento transversal, no para scripts completos de un sistema concreto.

## Common SQL Server pitfall

Cross-database Silkroad queries can fail with collation conflicts such as:

`Cannot resolve the collation conflict between "Korean_Wansung_CI_AS" and "SQL_Latin1_General_CP1_CI_AS" in the equal to operation.`

When joining or comparing string columns across databases, add an explicit `COLLATE` on one side of the comparison.

Example:

```sql
ON itemobj.NameStrID128 COLLATE Korean_Wansung_CI_AS = co.NameStrID128
```

Treat this as a default troubleshooting step for joins between `SILKROAD_R_SHARD`, `SILKROAD_R_CLIENT`, `SILKROAD_R_SYSTEMS` and other databases that may not share the same collation.
