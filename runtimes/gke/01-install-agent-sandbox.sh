#!/usr/bin/env bash
# Installs the open source Agent Sandbox controller and its CRDs
# (Sandbox, SandboxTemplate, SandboxClaim, SandboxWarmPool) onto the GKE
# cluster created by 00-create-cluster.sh.
#
# Docs: https://docs.cloud.google.com/kubernetes-engine/docs/how-to/how-install-agent-sandbox

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/00-config.sh"

MANIFEST_URL="https://github.com/kubernetes-sigs/agent-sandbox/releases/download/${AGENT_SANDBOX_VERSION}/sandbox-with-extensions.yaml"

log "Installing Agent Sandbox ${AGENT_SANDBOX_VERSION} controller + CRDs..."
kubectl apply -f "${MANIFEST_URL}"

log "Waiting for the controller to become ready (can take a few minutes on a fresh Autopilot cluster)..."
kubectl rollout status deployment/agent-sandbox-controller \
  --namespace=agent-sandbox-system --timeout=300s

log "Verifying CRDs..."
kubectl get crd \
  sandboxes.agents.x-k8s.io \
  sandboxtemplates.extensions.agents.x-k8s.io \
  sandboxclaims.extensions.agents.x-k8s.io \
  sandboxwarmpools.extensions.agents.x-k8s.io

log "Agent Sandbox installed. Next: ./deploy.sh"
