#!/usr/bin/env bash
# Sends a real test query to the agent deployed by deploy.sh.

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/00-config.sh"

RESOURCE_NAME_FILE="$(dirname "${BASH_SOURCE[0]}")/.agent_engine_resource_name"
[[ -f "${RESOURCE_NAME_FILE}" ]] || die "No deployment found. Run ./deploy.sh first."
RESOURCE_NAME="$(cat "${RESOURCE_NAME_FILE}")"

log "Querying ${RESOURCE_NAME}..."
python3 "$(dirname "${BASH_SOURCE[0]}")/test.py" "${RESOURCE_NAME}"
