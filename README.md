# One Agent, Three Runtimes

![One agent, three runtimes](images/hero-banner.png)

A hands-on companion repo for the Google Cloud Ambassadors article of the
same name. It deploys **one unmodified ADK agent** to three different Google
Cloud compute platforms, using well-commented `.sh` scripts built on
`gcloud`, `kubectl`, and the `adk` CLI:

| # | Runtime | What it is | Container? |
|---|---|---|---|
| 1 | [Vertex AI Agent Engine](runtimes/agent-engine/) | Fully managed Agent Platform runtime | Built & run *for* you (source-deploy; BYOC also supported) |
| 2 | [Cloud Run](runtimes/cloud-run/) | Serverless containers, scale to zero | You build it, Google runs it |
| 3 | [GKE, via Agent Sandbox](runtimes/gke/) | Kubernetes-native, gVisor-isolated Pod per agent | You build it, you schedule it |

The point isn't that any one of these is "best" -- it's to make the real
trade-offs between them concrete, using identical code as the control
variable.

![Architecture overview](images/01-architecture-overview.png)

## The agent

[`agent/trip_concierge_agent/`](agent/trip_concierge_agent/) is a small
[ADK (Agent Development Kit)](https://google.github.io/adk-docs/) agent with
two tools: `get_weather(city)` and `get_local_time(city)`, covering five
cities with mock weather data (so the demo runs with zero external API
keys) and real timezone math for the clock. It's deliberately simple --
the interesting part of this repo is *how* it's deployed, not what it does.

![Trip concierge agent](images/concierge-illustration.png)

The same agent code is used, byte-for-byte, by all three runtimes:

- **Agent Engine** deploys `agent/trip_concierge_agent/` directly -- no
  container of our own involved. This is a choice, not a limitation: Agent
  Engine also supports deploying from a Dockerfile or from a prebuilt
  container image in Artifact Registry (the same "bring your own
  container" model Cloud Run and GKE use) if you need that control. This
  repo uses the zero-Dockerfile source-deploy path because it's the
  simplest option Agent Engine offers.
- **Cloud Run** and **GKE** both run the *identical* container image, built
  once from [`agent/Dockerfile`](agent/Dockerfile) and
  [`agent/main.py`](agent/main.py) (a thin FastAPI wrapper around ADK's
  built-in API server).

![Deployment lifecycle comparison](images/02-deployment-lifecycle.png)

## Repo layout

```
agent/                    # The one agent, shared by all three runtimes
  trip_concierge_agent/   #   ADK agent package (agent.py + __init__.py)
  main.py                 #   FastAPI entrypoint (Cloud Run + GKE only)
  Dockerfile              #   Shared container image (Cloud Run + GKE only)
  requirements.txt
scripts/                  # Setup shared by every runtime
  00-config.sh             #   PROJECT_ID / REGION / image name defaults
  01-enable-apis.sh
  02-build-and-push-image.sh
  99-teardown-all.sh
runtimes/
  agent-engine/           # Runtime 1: deploy.sh / test.sh / teardown.sh
  cloud-run/              # Runtime 2: deploy.sh / test.sh / teardown.sh
  gke/                    # Runtime 3: cluster + Agent Sandbox install + deploy.sh / test.sh / teardown.sh
diagrams/                 # Mermaid source for the architecture diagrams
images/                   # Rendered diagrams + generated illustrations
```

Each `runtimes/<name>/` directory has its own README explaining what makes
that runtime's deployment model different from the other two.

## Quickstart

```bash
# 1. Point this repo at your GCP project (or export PROJECT_ID yourself)
gcloud config set project YOUR_PROJECT_ID

# 2. One-time setup
./scripts/01-enable-apis.sh
./scripts/02-build-and-push-image.sh   # builds the shared image for Cloud Run + GKE

# 3. Deploy to whichever runtime(s) you want to try
./runtimes/agent-engine/deploy.sh   && ./runtimes/agent-engine/test.sh
./runtimes/cloud-run/deploy.sh      && ./runtimes/cloud-run/test.sh
./runtimes/gke/deploy.sh            && ./runtimes/gke/test.sh

# 4. Clean up when you're done (avoid ongoing charges!)
./scripts/99-teardown-all.sh --full
```

Every script sources [`scripts/00-config.sh`](scripts/00-config.sh), which
picks sensible defaults (region `europe-west1`, your current `gcloud`
project) that you can override by exporting the same variable names before
running a script.

## Prerequisites

- A Google Cloud project with billing enabled
- `gcloud`, authenticated (`gcloud auth login`)
- `kubectl` (for the GKE runtime)
- Python 3.10+ and `pip install google-adk` (for the `adk` CLI used by the
  Agent Engine runtime, and to run the agent locally)

## Running the agent locally (no cloud involved)

```bash
cd agent
pip install -r requirements.txt
export GOOGLE_GENAI_USE_VERTEXAI=TRUE
export GOOGLE_CLOUD_PROJECT=YOUR_PROJECT_ID
export GOOGLE_CLOUD_LOCATION=europe-west1
uvicorn main:app --reload --port 8080
# then open http://localhost:8080 for the ADK dev UI, or curl /list-apps
```

## License

Apache 2.0 -- see [LICENSE](LICENSE).
