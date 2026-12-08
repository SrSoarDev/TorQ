# Google Cloud

## Entorno de desarrollo

Proyecto `torq-517103` (hace de `car-meeting-dev`), región `us-east1` (ADR 0002).

| Recurso | Detalle |
|---|---|
| Presupuesto | 5 USD al mes, avisos al 50, 90 y 100 %. **Avisa, no corta el gasto** |
| Cuenta `torq-run` | Con la que corren los servicios. Solo lee y escribe objetos del bucket |
| Cuenta `torq-deploy` | Publica imágenes en el repositorio, despliega en Cloud Run y puede usar `torq-run` |
| Artifact Registry `torq` | Imágenes Docker. Borra las de más de 30 días y conserva siempre las 5 últimas |
| Bucket `torq-517103-media` | Privado, con acceso público bloqueado |
| Secret Manager | Habilitado. **Aún no hay secretos** |

No hay claves de cuentas de servicio y no deben crearse: la CI se autenticará con Workload Identity Federation (#83).

Un servicio de Cloud Run solo será público cuando se autorice expresamente: `torq-deploy` no puede cambiar permisos.

## Secretos

Cada secreto se crea en Secret Manager cuando exista, y se da `roles/secretmanager.secretAccessor` a `torq-run` solo sobre ese secreto. Nunca van al repo.

## Crear otro entorno (por ejemplo `car-meeting-prod`)

1. Mide la latencia y confirma precios de la región (pendiente según ADR 0002).
2. Crea el proyecto y vincúlale la facturación.
3. Ejecuta `bash infra/gcp/crear-entorno.sh <id-del-proyecto>` una sola vez, con permisos de propietario.
4. Revisa el importe del presupuesto: el del script es para desarrollo.
