#!/usr/bin/env bash
# Deletes the Agent Engine deployment created by deploy.sh, including its
# auto-generated managed session resource.

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/00-config.sh"

RESOURCE_NAME_FILE="$(dirname "${BASH_SOURCE[0]}")/.agent_engine_resource_name"
[[ -f "${RESOURCE_NAME_FILE}" ]] || die "No deployment found (${RESOURCE_NAME_FILE} missing). Nothing to delete."
RESOURCE_NAME="$(cat "${RESOURCE_NAME_FILE}")"

log "Deleting ${RESOURCE_NAME}..."
python3 - "$RESOURCE_NAME" <<'PYEOF'
import sys
import vertexai
from vertexai import agent_engines
import os

resource_name = sys.argv[1]
vertexai.init(project=os.environ["PROJECT_ID"], location=os.environ["REGION"])
agent_engines.get(resource_name).delete(force=True)
print(f"Deleted {resource_name}")
PYEOF

rm -f "${RESOURCE_NAME_FILE}"
log "Teardown complete."
