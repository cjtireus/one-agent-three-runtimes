#!/usr/bin/env bash
# Creates the GKE Autopilot cluster used by the Agent Sandbox runtime, if it
# doesn't already exist, and configures kubectl to talk to it.
#
# Agent Sandbox supports both GKE Standard and GKE Autopilot; we use
# Autopilot here to keep node management out of scope for this demo --
# gVisor isolation is available on Autopilot by default.

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/00-config.sh"

if gcloud container clusters describe "${GKE_CLUSTER_NAME}" \
    --region="${REGION}" --project="${PROJECT_ID}" >/dev/null 2>&1; then
  log "Cluster '${GKE_CLUSTER_NAME}' already exists, skipping creation."
else
  log "Creating GKE Autopilot cluster '${GKE_CLUSTER_NAME}' in ${REGION} (this takes ~10 minutes)..."
  gcloud container clusters create-auto "${GKE_CLUSTER_NAME}" \
    --location="${REGION}" \
    --project="${PROJECT_ID}"
fi

log "Fetching cluster credentials for kubectl..."
gcloud container clusters get-credentials "${GKE_CLUSTER_NAME}" \
  --region="${REGION}" --project="${PROJECT_ID}"

log "Cluster ready. Next: ./01-install-agent-sandbox.sh"
