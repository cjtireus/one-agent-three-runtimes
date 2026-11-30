#!/usr/bin/env bash
# Deletes the agent's Sandbox + Service from the cluster.
#
# By default this leaves the GKE cluster and the Agent Sandbox controller
# running, since they're infrastructure you'd normally reuse for more than
# one agent. Pass --full to tear all of it down, including the cluster
# itself (this is the most expensive part of the whole demo to leave
# running, so don't forget it if you're done for good).

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/00-config.sh"

log "Deleting trip-concierge Sandbox and Service..."
kubectl delete service trip-concierge-service --ignore-not-found
kubectl delete sandbox trip-concierge-sandbox --ignore-not-found

if [[ "${1:-}" == "--full" ]]; then
  warn "Deleting the entire GKE cluster '${GKE_CLUSTER_NAME}' (this also removes the Agent Sandbox controller)..."
  gcloud container clusters delete "${GKE_CLUSTER_NAME}" \
    --region="${REGION}" --project="${PROJECT_ID}" --quiet
else
  log "Cluster '${GKE_CLUSTER_NAME}' and the Agent Sandbox controller were left running."
  log "To delete everything including the cluster: ./teardown.sh --full"
fi

log "Teardown complete."
