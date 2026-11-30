#!/usr/bin/env bash
# Deploys the shared container image (built by
# scripts/02-build-and-push-image.sh) onto GKE as an Agent Sandbox resource,
# and exposes it with a standard Kubernetes Service.
#
# Prerequisites (run once, or let this script chain them for you):
#   ./00-create-cluster.sh
#   ./01-install-agent-sandbox.sh

GKE_RUNTIME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${GKE_RUNTIME_DIR}/../../scripts/00-config.sh"

"${GKE_RUNTIME_DIR}/00-create-cluster.sh"
"${GKE_RUNTIME_DIR}/01-install-agent-sandbox.sh"

PROJECT_NUMBER="$(gcloud projects describe "${PROJECT_ID}" --format="value(projectNumber)")"

log "Granting the 'default' Kubernetes service account (default namespace) Vertex AI access via Workload Identity Federation..."
gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --role="roles/aiplatform.user" \
  --member="principal://iam.googleapis.com/projects/${PROJECT_NUMBER}/locations/global/workloadIdentityPools/${PROJECT_ID}.svc.id.goog/subject/ns/default/sa/default" \
  --condition=None \
  --quiet >/dev/null

MANIFEST_DIR="$(mktemp -d)"
sed \
  -e "s|__IMAGE_URL__|${IMAGE_URL}|g" \
  -e "s|__PROJECT_ID__|${PROJECT_ID}|g" \
  -e "s|__REGION__|${REGION}|g" \
  "${GKE_RUNTIME_DIR}/k8s/sandbox.yaml" > "${MANIFEST_DIR}/sandbox.yaml"

log "Applying Sandbox and Service manifests..."
kubectl apply -f "${MANIFEST_DIR}/sandbox.yaml"
kubectl apply -f "${GKE_RUNTIME_DIR}/k8s/service.yaml"

log "Waiting for the Sandbox's Pod to be ready..."
kubectl wait pod -l app=trip-concierge-agent --for=condition=Ready --timeout=300s

log "Waiting for the LoadBalancer external IP (can take a few minutes)..."
kubectl wait service/trip-concierge-service \
  --for=jsonpath='{.status.loadBalancer.ingress[0].ip}' --timeout=300s

EXTERNAL_IP="$(kubectl get service trip-concierge-service -o jsonpath='{.status.loadBalancer.ingress[0].ip}')"
log "Deployed. Service reachable at: http://${EXTERNAL_IP}"
log "Next: ./test.sh"
