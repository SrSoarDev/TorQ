#!/usr/bin/env bash
# Crea la base de un entorno de TorQ en GCP. Uso: crear-entorno.sh <id-del-proyecto>
# El proyecto debe existir y tener facturación. Ejecutar una sola vez por proyecto.
set -euo pipefail

PROYECTO="${1:?Falta el id del proyecto}"
REGION=us-east1
EJECUCION="torq-run@$PROYECTO.iam.gserviceaccount.com"
DESPLIEGUE="torq-deploy@$PROYECTO.iam.gserviceaccount.com"
BUCKET="gs://$PROYECTO-media"
CUENTA="$(gcloud billing projects describe "$PROYECTO" --format='value(billingAccountName)')"
NUMERO="$(gcloud projects describe "$PROYECTO" --format='value(projectNumber)')"

gcloud services enable --project "$PROYECTO" run.googleapis.com artifactregistry.googleapis.com \
  secretmanager.googleapis.com iam.googleapis.com iamcredentials.googleapis.com billingbudgets.googleapis.com

# Presupuesto: avisa, no corta el gasto. Ignora créditos para avisar también durante la prueba.
gcloud billing budgets create --billing-account="${CUENTA#billingAccounts/}" --billing-project="$PROYECTO" \
  --display-name="TorQ $PROYECTO" --budget-amount=5USD --filter-projects="projects/$NUMERO" \
  --credit-types-treatment=exclude-all-credits \
  --threshold-rule=percent=0.5 --threshold-rule=percent=0.9 --threshold-rule=percent=1.0

gcloud iam service-accounts create torq-run --project "$PROYECTO" --display-name="TorQ ejecución"
gcloud iam service-accounts create torq-deploy --project "$PROYECTO" --display-name="TorQ despliegue"

gcloud artifacts repositories create torq --project "$PROYECTO" --location="$REGION" --repository-format=docker
gcloud artifacts repositories set-cleanup-policies torq --project "$PROYECTO" --location="$REGION" \
  --no-dry-run --policy="$(dirname "$0")/limpieza-imagenes.json"

gcloud storage buckets create "$BUCKET" --project "$PROYECTO" --location="$REGION" \
  --uniform-bucket-level-access --public-access-prevention

# Permisos mínimos. La cuenta de ejecución solo accede a objetos de su bucket.
sleep 15 # las cuentas nuevas tardan en propagarse
gcloud storage buckets add-iam-policy-binding "$BUCKET" \
  --member="serviceAccount:$EJECUCION" --role=roles/storage.objectUser
gcloud artifacts repositories add-iam-policy-binding torq --project "$PROYECTO" --location="$REGION" \
  --member="serviceAccount:$DESPLIEGUE" --role=roles/artifactregistry.writer
gcloud projects add-iam-policy-binding "$PROYECTO" \
  --member="serviceAccount:$DESPLIEGUE" --role=roles/run.developer --condition=None
gcloud iam service-accounts add-iam-policy-binding "$EJECUCION" --project "$PROYECTO" \
  --member="serviceAccount:$DESPLIEGUE" --role=roles/iam.serviceAccountUser
