#!/usr/bin/env bash
# Deploys the shared container image (built by
# scripts/02-build-and-push-image.sh) to Cloud Run.
#
# Docs: https://cloud.google.com/run/docs/quickstarts/build-and-deploy/deploy-python-adk-service

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/00-config.sh"

RUNTIME_SA="$(gcloud iam service-accounts list --project="${PROJECT_ID}" \
  --filter="email ~ -compute@developer.gserviceaccount.com" \
  --format="value(email)" | head -1)"
[[ -n "${RUNTIME_SA}" ]] || die "Could not find the Compute Engine default service account."

log "Ensuring ${RUNTIME_SA} can call Vertex AI (roles/aiplatform.user)..."
gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:${RUNTIME_SA}" \
  --role="roles/aiplatform.user" \
  --condition=None \
  --quiet >/dev/null

log "Deploying ${IMAGE_URL} to Cloud Run service '${CLOUD_RUN_SERVICE_NAME}'..."
gcloud run deploy "${CLOUD_RUN_SERVICE_NAME}" \
  --image="${IMAGE_URL}" \
  --region="${REGION}" \
  --project="${PROJECT_ID}" \
  --allow-unauthenticated \
  --set-env-vars="GOOGLE_CLOUD_PROJECT=${PROJECT_ID},GOOGLE_CLOUD_LOCATION=${REGION},GOOGLE_GENAI_USE_VERTEXAI=TRUE"

SERVICE_URL="$(gcloud run services describe "${CLOUD_RUN_SERVICE_NAME}" \
  --region="${REGION}" --project="${PROJECT_ID}" --format="value(status.url)")"

log "Deployed: ${SERVICE_URL}"
log "Next: ./test.sh"
