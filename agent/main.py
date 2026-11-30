"""FastAPI entrypoint used to serve the agent as an HTTP container.

This file is what turns the plain ADK agent in trip_concierge_agent/ into a
servable container -- it is used identically by the Cloud Run and GKE
(Agent Sandbox) runtimes, built into the same container image. Agent Engine
does NOT use this file: it packages and serves the agent code itself.

Run locally with:
    uvicorn main:app --host 0.0.0.0 --port 8080
"""

import os

import uvicorn
from fastapi import FastAPI
from google.adk.cli.fast_api import get_fast_api_app

# The directory this file lives in also contains the trip_concierge_agent/
# package, so ADK auto-discovers it as an available "app".
AGENT_DIR = os.path.dirname(os.path.abspath(__file__))

# Keep session state in-memory. For a production deployment you would point
# this at a persistent store (e.g. a Cloud SQL / SQLite file or the managed
# Agent Platform session service) so sessions survive a restart.
SESSION_SERVICE_URI = None

ALLOWED_ORIGINS = ["*"]

# Serve the ADK dev web UI alongside the API so you can also just open the
# service URL in a browser and chat with the agent.
SERVE_WEB_INTERFACE = True

app: FastAPI = get_fast_api_app(
    agents_dir=AGENT_DIR,
    session_service_uri=SESSION_SERVICE_URI,
    allow_origins=ALLOWED_ORIGINS,
    web=SERVE_WEB_INTERFACE,
)

if __name__ == "__main__":
    # Cloud Run and GKE both inject the listen port via $PORT / a fixed
    # containerPort -- default to 8080 for local runs.
    uvicorn.run(app, host="0.0.0.0", port=int(os.environ.get("PORT", 8080)))
