#!/usr/bin/env bash
# Exercises the deployed Cloud Run service with the same three calls the ADK
# API server expects from any client: list apps, create a session, run a
# query.

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/00-config.sh"

SERVICE_URL="$(gcloud run services describe "${CLOUD_RUN_SERVICE_NAME}" \
  --region="${REGION}" --project="${PROJECT_ID}" --format="value(status.url)" 2>/dev/null)"
[[ -n "${SERVICE_URL}" ]] || die "Service '${CLOUD_RUN_SERVICE_NAME}' not found. Run ./deploy.sh first."

log "Service URL: ${SERVICE_URL}"

log "1. Listing available apps..."
curl -sf "${SERVICE_URL}/list-apps"
echo

log "2. Creating a session..."
curl -sf -X POST "${SERVICE_URL}/apps/trip_concierge_agent/users/demo-user/sessions/demo-session" \
  -H "Content-Type: application/json" -d '{}'
echo

log "3. Asking the agent a question..."
curl -sf -X POST "${SERVICE_URL}/run" \
  -H "Content-Type: application/json" \
  -d '{
        "appName": "trip_concierge_agent",
        "userId": "demo-user",
        "sessionId": "demo-session",
        "newMessage": {
          "role": "user",
          "parts": [{"text": "What is the weather like in London, and what time is it there?"}]
        }
      }' | python3 -m json.tool
