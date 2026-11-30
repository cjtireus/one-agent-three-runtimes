#!/usr/bin/env bash
# Shared configuration, sourced by every other script in this repo.
#
# Usage: `source "$(dirname "$0")/../scripts/00-config.sh"` (adjust the
# relative path depending on how deep the calling script lives).
#
# Override any of these by exporting them in your shell before running a
# script, e.g.:
#   PROJECT_ID=my-other-project ./runtimes/cloud-run/deploy.sh

set -euo pipefail

# --- Resolve the repo root regardless of which script sourced this file ---
SCRIPT_DIR_00_CONFIG="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export REPO_ROOT="$(cd "${SCRIPT_DIR_00_CONFIG}/.." && pwd)"
export AGENT_DIR="${REPO_ROOT}/agent"
export AGENT_PACKAGE_DIR="${AGENT_DIR}/trip_concierge_agent"

# --- Google Cloud project / region ---
export PROJECT_ID="${PROJECT_ID:-$(gcloud config get-value project 2>/dev/null)}"
export REGION="${REGION:-europe-west1}"

# --- Shared container image (built once, used by Cloud Run + GKE) ---
export AR_REPO_NAME="${AR_REPO_NAME:-one-agent-three-runtimes}"
export IMAGE_NAME="${IMAGE_NAME:-trip-concierge-agent}"
export IMAGE_TAG="${IMAGE_TAG:-latest}"
export IMAGE_URL="${REGION}-docker.pkg.dev/${PROJECT_ID}/${AR_REPO_NAME}/${IMAGE_NAME}:${IMAGE_TAG}"

# --- Agent Engine (Agent Runtime) ---
export AGENT_ENGINE_DISPLAY_NAME="${AGENT_ENGINE_DISPLAY_NAME:-Trip Concierge (Agent Engine)}"

# --- Cloud Run ---
export CLOUD_RUN_SERVICE_NAME="${CLOUD_RUN_SERVICE_NAME:-trip-concierge-cloud-run}"

# --- GKE (Agent Sandbox) ---
export GKE_CLUSTER_NAME="${GKE_CLUSTER_NAME:-one-agent-gke-demo}"
export AGENT_SANDBOX_VERSION="${AGENT_SANDBOX_VERSION:-v1.0.6}"

# --- Helpers ---
log() { printf '\033[1;34m==>\033[0m %s\n' "$*" >&2; }
warn() { printf '\033[1;33m==> WARNING:\033[0m %s\n' "$*" >&2; }
die() { printf '\033[1;31m==> ERROR:\033[0m %s\n' "$*" >&2; exit 1; }

if [[ -z "${PROJECT_ID}" ]]; then
  die "No PROJECT_ID set and no default gcloud project configured. Run: gcloud config set project YOUR_PROJECT_ID"
fi

log "Using PROJECT_ID=${PROJECT_ID} REGION=${REGION}"
