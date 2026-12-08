# ADR 0002: Región us-east1 y base de datos solo en local por ahora

**Estado:** aceptado (HU-88)

## Contexto

La arquitectura (§5.3) dejaba pendiente la región de GCP. El proyecto está en una etapa sin tablas de producto y queremos evitar costos fijos.

## Decisión

- Desplegar en `us-east1`.
- Usar la base de datos local (`compose.yaml`) y crear Cloud SQL más adelante, cuando haga falta un entorno compartido.

## Latencia

**No se midió** desde República Dominicana: gcping.com, la herramienta prevista, dejó de funcionar. La región se eligió por cercanía geográfica, sin comparar datos de latencia ni de precio entre regiones.

## Consecuencias

- Antes de crear producción hay que medir la latencia y confirmar precios; mover datos de región después es costoso.
- Hasta que exista Cloud SQL, nada desplegado puede persistir datos.
