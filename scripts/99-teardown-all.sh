#!/usr/bin/env bash
# Tears down everything this demo created, across all three runtimes, plus
# the shared Artifact Registry repo. Pass --full to also delete the GKE
# cluster (the most expensive resource to leave running).
#
# Safe to re-run: every step tolerates "already deleted" / "not found".

source "$(dirname "${BASH_SOURCE[0]}")/00-config.sh"

GKE_FLAG=""
[[ "${1:-}" == "--full" ]] && GKE_FLAG="--full"

log "Tearing down Agent Engine deployment..."
"${REPO_ROOT}/runtimes/agent-engine/teardown.sh" || warn "Agent Engine teardown step reported an issue (continuing)."

log "Tearing down Cloud Run service..."
"${REPO_ROOT}/runtimes/cloud-run/teardown.sh" || warn "Cloud Run teardown step reported an issue (continuing)."

log "Tearing down GKE workload${GKE_FLAG:+ and cluster}..."
"${REPO_ROOT}/runtimes/gke/teardown.sh" ${GKE_FLAG} || warn "GKE teardown step reported an issue (continuing)."

log "Deleting the shared Artifact Registry repo '${AR_REPO_NAME}'..."
gcloud artifacts repositories delete "${AR_REPO_NAME}" \
  --location="${REGION}" --project="${PROJECT_ID}" --quiet || \
  warn "Artifact Registry repo deletion reported an issue (continuing)."

log "All teardown steps attempted. Review 'gcloud run services list', 'gcloud container clusters list', and the Agent Engine console to confirm nothing billable is left running."
