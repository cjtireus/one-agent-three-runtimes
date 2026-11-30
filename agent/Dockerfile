# Shared container image for the Cloud Run and GKE (Agent Sandbox) runtimes.
#
# This is the one image built once by scripts/02-build-and-push-image.sh and
# reused, unchanged, by both runtimes/cloud-run/deploy.sh and
# runtimes/gke/deploy.sh -- the point being that Cloud Run and GKE run the
# *identical* container; only how it's scheduled and exposed differs.
#
# Agent Engine does not use this Dockerfile: Agent Platform builds and
# manages its own container from the agent's source code.

FROM python:3.13-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Use a numeric UID (not just a named user) for the USER directive below.
# Kubernetes' runAsNonRoot check (required by Agent Sandbox's security
# policy on GKE) can't resolve a non-numeric username without running the
# image first, and fails closed with "cannot verify user is non-root" if
# USER is a name instead of a number.
RUN adduser --disabled-password --gecos "" --uid 1001 appuser && \
    chown -R appuser:appuser /app

COPY . .

USER 1001
ENV PATH="/home/appuser/.local/bin:$PATH"

# Cloud Run sets $PORT itself; our GKE manifests set it to 8080 explicitly.
ENV PORT=8080
EXPOSE 8080

CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port ${PORT}"]
