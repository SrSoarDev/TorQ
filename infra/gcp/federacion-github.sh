#!/usr/bin/env bash
# Permite que la CI de la rama main despliegue sin claves. Uso: federacion-github.sh <id-del-proyecto>
# Ejecutar una sola vez, después de crear-entorno.sh.
set -euo pipefail

PROYECTO="${1:?Falta el id del proyecto}"
REPO_ID=1474549688 # SrSoarDev/TorQ; el id no cambia aunque se renombre
DESPLIEGUE="torq-deploy@$PROYECTO.iam.gserviceaccount.com"
NUMERO="$(gcloud projects describe "$PROYECTO" --format='value(projectNumber)')"

gcloud services enable --project "$PROYECTO" sts.googleapis.com
gcloud iam workload-identity-pools create github --project "$PROYECTO" --location=global
gcloud iam workload-identity-pools providers create-oidc torq --project "$PROYECTO" --location=global \
  --workload-identity-pool=github --issuer-uri=https://token.actions.githubusercontent.com \
  --attribute-mapping='google.subject=assertion.sub,attribute.repository_id=assertion.repository_id' \
  --attribute-condition="assertion.repository_id=='$REPO_ID' && assertion.ref=='refs/heads/main'"
gcloud iam service-accounts add-iam-policy-binding "$DESPLIEGUE" --project "$PROYECTO" \
  --role=roles/iam.workloadIdentityUser \
  --member="principalSet://iam.googleapis.com/projects/$NUMERO/locations/global/workloadIdentityPools/github/attribute.repository_id/$REPO_ID"

# Para comprobar los servicios privados después de desplegar.
gcloud projects add-iam-policy-binding "$PROYECTO" \
  --member="serviceAccount:$DESPLIEGUE" --role=roles/run.invoker --condition=None
