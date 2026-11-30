#!/usr/bin/env bash
# Builds the ONE container image shared by the Cloud Run and GKE runtimes,
# and pushes it to Artifact Registry. Agent Engine does not use this image
# (see runtimes/agent-engine/deploy.sh) -- it builds its own container from
# the agent's source directly.
#
# Run this once before runtimes/cloud-run/deploy.sh or runtimes/gke/deploy.sh,
# and again any time you change agent/ code.

source "$(dirname "${BASH_SOURCE[0]}")/00-config.sh"

log "Ensuring Artifact Registry repo '${AR_REPO_NAME}' exists in ${REGION}..."
if ! gcloud artifacts repositories describe "${AR_REPO_NAME}" \
      --location="${REGION}" --project="${PROJECT_ID}" >/dev/null 2>&1; then
  gcloud artifacts repositories create "${AR_REPO_NAME}" \
    --repository-format=docker \
    --location="${REGION}" \
    --project="${PROJECT_ID}" \
    --description="Images for the one-agent-three-runtimes demo"
else
  log "Repo already exists, skipping creation."
fi

log "Building and pushing ${IMAGE_URL} via Cloud Build..."
gcloud builds submit \
  --tag "${IMAGE_URL}" \
  --project="${PROJECT_ID}" \
  "${AGENT_DIR}"

log "Image pushed: ${IMAGE_URL}"
log "Verify with: gcloud artifacts docker images list ${REGION}-docker.pkg.dev/${PROJECT_ID}/${AR_REPO_NAME} --project=${PROJECT_ID}"
