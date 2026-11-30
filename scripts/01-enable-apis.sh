#!/usr/bin/env bash
# Enables every Google Cloud API used across all three runtimes.
#
# Safe to re-run -- `gcloud services enable` is idempotent.

source "$(dirname "${BASH_SOURCE[0]}")/00-config.sh"

log "Enabling required APIs on ${PROJECT_ID} (this can take a minute the first time)..."

gcloud services enable \
  aiplatform.googleapis.com \
  run.googleapis.com \
  cloudbuild.googleapis.com \
  artifactregistry.googleapis.com \
  container.googleapis.com \
  --project="${PROJECT_ID}"

log "APIs enabled."
