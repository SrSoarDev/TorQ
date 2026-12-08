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

No hay claves de cuentas de servicio y no deben crearse: la CI se autentica con Workload Identity Federation, que solo acepta la rama `main` de este repo.

Un servicio de Cloud Run solo será público cuando se autorice expresamente: `torq-deploy` no puede cambiar permisos.

## Despliegue

Al fusionar en `main`, y si la CI pasa, se despliegan `torq-api` y `torq-web` en Cloud Run y se comprueba que responden. Todavía no hay workers (#82) ni base de datos en la nube (#98).

### Entrar en dev

Los servicios son **privados**. Con tu cuenta autorizada:

```bash
gcloud run services proxy torq-web --project torq-517103 --region us-east1   # http://localhost:8080
gcloud run services proxy torq-api --project torq-517103 --region us-east1 --port 8081
```

Para dar acceso a otra persona: `gcloud run services add-iam-policy-binding <servicio> --member=user:<correo> --role=roles/run.invoker`, con el mismo proyecto y región.

### Volver a la versión anterior

```bash
gcloud run revisions list --service torq-api --project torq-517103 --region us-east1
gcloud run services update-traffic torq-api --to-revisions=<revisión>=100 --project torq-517103 --region us-east1
```

Si la comprobación falla, la versión nueva ya está recibiendo tráfico: hay que volver con estos comandos. Después de revertir, el tráfico queda fijado a esa revisión; cuando el arreglo esté desplegado, ejecuta `update-traffic <servicio> --to-latest`.

## Secretos

Cada secreto se crea en Secret Manager cuando exista, y se da `roles/secretmanager.secretAccessor` a `torq-run` solo sobre ese secreto. Nunca van al repo.

## Crear otro entorno (por ejemplo `car-meeting-prod`)

1. Mide la latencia y confirma precios de la región (pendiente según ADR 0002).
2. Crea el proyecto y vincúlale la facturación.
3. Ejecuta una sola vez, con permisos de propietario, `bash infra/gcp/crear-entorno.sh <id-del-proyecto>` y después `bash infra/gcp/federacion-github.sh <id-del-proyecto>`.
4. Revisa el importe del presupuesto: el del script es para desarrollo.
