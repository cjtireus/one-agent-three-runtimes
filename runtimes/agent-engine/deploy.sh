#!/usr/bin/env bash
# Deploys the agent to Vertex AI Agent Engine (part of Google Cloud's Agent
# Platform / "Agent Runtime").
#
# This is the ONLY one of the three runtimes that does not use a Dockerfile
# or our own container image -- `adk deploy agent_engine` ships the agent's
# Python source straight to Agent Platform, which builds and manages the
# container for you. Compare with runtimes/cloud-run/deploy.sh and
# runtimes/gke/deploy.sh, which both deploy the image built by
# scripts/02-build-and-push-image.sh.
#
# Docs: https://adk.dev/deploy/agent-runtime/deploy/

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/00-config.sh"

command -v adk >/dev/null 2>&1 || die "The 'adk' CLI is not installed. Run: pip install google-adk"

RESOURCE_NAME_FILE="$(dirname "${BASH_SOURCE[0]}")/.agent_engine_resource_name"
DEPLOY_LOG="$(mktemp)"

log "Deploying ${AGENT_PACKAGE_DIR} to Agent Engine in ${PROJECT_ID}/${REGION}..."
log "(This packages your agent code, builds a managed container behind the"
log " scenes, and can take several minutes the first time.)"

adk deploy agent_engine \
  --project="${PROJECT_ID}" \
  --region="${REGION}" \
  --display_name="${AGENT_ENGINE_DISPLAY_NAME}" \
  "${AGENT_PACKAGE_DIR}" | tee "${DEPLOY_LOG}"

RESOURCE_NAME="$(grep -oE 'projects/[0-9]+/locations/[a-z0-9-]+/reasoningEngines/[0-9]+' "${DEPLOY_LOG}" | tail -1)"

if [[ -z "${RESOURCE_NAME}" ]]; then
  die "Could not find the deployed resource name in the adk output above. Check the log for errors."
fi

echo "${RESOURCE_NAME}" > "${RESOURCE_NAME_FILE}"
log "Deployed. Resource name saved to ${RESOURCE_NAME_FILE}:"
log "  ${RESOURCE_NAME}"
log "Next: ./test.sh"
