# ADR 0001: Migraciones SQL con node-pg-migrate

**Estado:** aceptado (HU-81)

## Contexto

La arquitectura (§8) pide migraciones versionadas, ejecutadas por el despliegue y reversibles cuando sea posible. Aún no se ha elegido cómo accederá la API a los datos.

## Decisión

Usar `node-pg-migrate` con archivos SQL en `apps/api/migrations`, cada uno con sus secciones `Up` y `Down`.

## Consecuencias

- El SQL de PostGIS y las restricciones se escriben tal cual, sin capas intermedias.
- No obliga a usar un ORM; esa decisión queda abierta.
- No genera migraciones a partir de modelos: se escriben a mano.
