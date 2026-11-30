# Runtime 2: Cloud Run

The "bring your own container, we handle the rest" path. Cloud Run runs the
exact same container image used by the GKE runtime, scales it to zero when
idle, and scales it back up on demand.

## Prerequisites

- `../../scripts/01-enable-apis.sh` has been run once
- The shared image has been built and pushed:
  `../../scripts/02-build-and-push-image.sh`

## Deploy

```bash
./deploy.sh
```

This grants the Compute Engine default service account `roles/aiplatform.user`
(so the container can call Gemini via Vertex AI) and deploys
`${IMAGE_URL}` as a public (`--allow-unauthenticated`) Cloud Run service.

## Test

```bash
./test.sh
```

Runs the three calls any ADK API-server client makes: list the available
apps, create a session, then send a message and print the agent's response.

## Teardown

```bash
./teardown.sh
```

Deletes the Cloud Run service. (The container image and Artifact Registry
repo are shared with the GKE runtime -- see `../../scripts/99-teardown-all.sh`
to remove those too.)

## Why this feels different from the other two runtimes

You own the container (see `../../agent/Dockerfile`), but not the servers:
no cluster, no nodes, no YAML. `gcloud run deploy` is the entire deployment
surface. Compare with `../gke/`, which runs this *same* image but asks you
to also think about a cluster, a Pod spec, and a Service.
