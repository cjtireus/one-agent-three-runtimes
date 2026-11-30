#!/usr/bin/env bash
# Exercises the Agent Sandbox deployment with the same three calls used by
# the Cloud Run test script -- same API, different runtime.

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/00-config.sh"

EXTERNAL_IP="$(kubectl get service trip-concierge-service -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null)"
[[ -n "${EXTERNAL_IP}" ]] || die "No external IP found for trip-concierge-service. Run ./deploy.sh first."
BASE_URL="http://${EXTERNAL_IP}"

log "Service URL: ${BASE_URL}"

log "1. Listing available apps..."
curl -sf "${BASE_URL}/list-apps"
echo

log "2. Creating a session..."
curl -sf -X POST "${BASE_URL}/apps/trip_concierge_agent/users/demo-user/sessions/demo-session" \
  -H "Content-Type: application/json" -d '{}'
echo

log "3. Asking the agent a question..."
curl -sf -X POST "${BASE_URL}/run" \
  -H "Content-Type: application/json" \
  -d '{
        "appName": "trip_concierge_agent",
        "userId": "demo-user",
        "sessionId": "demo-session",
        "newMessage": {
          "role": "user",
          "parts": [{"text": "What is the weather like in New York, and what time is it there?"}]
        }
      }' | python3 -m json.tool
