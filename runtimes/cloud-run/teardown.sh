#!/usr/bin/env bash
# Deletes the Cloud Run service created by deploy.sh.

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/00-config.sh"

log "Deleting Cloud Run service '${CLOUD_RUN_SERVICE_NAME}'..."
gcloud run services delete "${CLOUD_RUN_SERVICE_NAME}" \
  --region="${REGION}" --project="${PROJECT_ID}" --quiet

log "Teardown complete."
