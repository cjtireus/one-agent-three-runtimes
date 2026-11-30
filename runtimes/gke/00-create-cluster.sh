#!/usr/bin/env bash
# Creates the GKE Autopilot cluster used by the Agent Sandbox runtime, if it
# doesn't already exist, and configures kubectl to talk to it.
#
# Agent Sandbox supports both GKE Standard and GKE Autopilot; we use
# Autopilot here to keep node management out of scope for this demo --
# gVisor isolation is available on Autopilot by default.

source "$(dirname "${BASH_SOURCE[0]}")/../../scripts/00-config.sh"

# Many fresh/sandbox projects don't have a "default" VPC (either never
# created, or deliberately removed by org policy), which makes a plain
# `gcloud container clusters create-auto` fail with "has no network named
# default". Rather than depend on that, create (or reuse) our own small
# dedicated VPC + subnet for this demo.
GKE_NETWORK_NAME="${GKE_NETWORK_NAME:-one-agent-three-runtimes-vpc}"
GKE_SUBNET_NAME="${GKE_SUBNET_NAME:-one-agent-three-runtimes-subnet}"

if gcloud compute networks describe "${GKE_NETWORK_NAME}" --project="${PROJECT_ID}" >/dev/null 2>&1; then
  log "VPC '${GKE_NETWORK_NAME}' already exists, skipping creation."
else
  log "Creating dedicated VPC '${GKE_NETWORK_NAME}' for this demo..."
  gcloud compute networks create "${GKE_NETWORK_NAME}" \
    --project="${PROJECT_ID}" \
    --subnet-mode=custom
fi

if gcloud compute networks subnets describe "${GKE_SUBNET_NAME}" \
    --region="${REGION}" --project="${PROJECT_ID}" >/dev/null 2>&1; then
  log "Subnet '${GKE_SUBNET_NAME}' already exists, skipping creation."
else
  log "Creating subnet '${GKE_SUBNET_NAME}' in ${REGION}..."
  gcloud compute networks subnets create "${GKE_SUBNET_NAME}" \
    --project="${PROJECT_ID}" \
    --network="${GKE_NETWORK_NAME}" \
    --region="${REGION}" \
    --range=10.60.0.0/20
fi

if gcloud container clusters describe "${GKE_CLUSTER_NAME}" \
    --region="${REGION}" --project="${PROJECT_ID}" >/dev/null 2>&1; then
  log "Cluster '${GKE_CLUSTER_NAME}' already exists, skipping creation."
else
  log "Creating GKE Autopilot cluster '${GKE_CLUSTER_NAME}' in ${REGION} (this takes ~10 minutes)..."
  gcloud container clusters create-auto "${GKE_CLUSTER_NAME}" \
    --location="${REGION}" \
    --project="${PROJECT_ID}" \
    --network="${GKE_NETWORK_NAME}" \
    --subnetwork="${GKE_SUBNET_NAME}"
fi

log "Fetching cluster credentials for kubectl..."
gcloud container clusters get-credentials "${GKE_CLUSTER_NAME}" \
  --region="${REGION}" --project="${PROJECT_ID}"

log "Cluster ready. Next: ./01-install-agent-sandbox.sh"
