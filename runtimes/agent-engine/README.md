# Runtime 1: Vertex AI Agent Engine (Agent Platform)

The fully managed path. You hand Agent Platform your agent's Python source;
it builds, containerizes, and runs it for you. There is no Dockerfile, no
Artifact Registry image, and no infrastructure to manage.

> **This is the path we chose, not the only path Agent Engine offers.**
> Agent Engine also supports deploying from a Dockerfile or from a
> prebuilt container image already in Artifact Registry -- the same
> "bring your own container" model `../cloud-run/` and `../gke/` use. We
> picked source-deploy here because it's the zero-Dockerfile option, which
> makes the contrast with the other two runtimes sharper. See the
> [deployment methods reference](https://docs.cloud.google.com/agent-builder/agent-engine/deploy)
> if your use case needs the Dockerfile or container-image path instead.

## Prerequisites

- `gcloud` authenticated, with `PROJECT_ID` set in your shell or via
  `../../scripts/00-config.sh` defaults
- The `adk` CLI installed: `pip install google-adk`
- APIs enabled: run `../../scripts/01-enable-apis.sh` once

## Deploy

```bash
./deploy.sh
```

This runs `adk deploy agent_engine` against `agent/trip_concierge_agent/`,
waits for the managed build to finish, and saves the resulting
`reasoningEngines` resource name to `.agent_engine_resource_name` for the
test/teardown scripts to use.

## Test

```bash
./test.sh
```

Sends one real query ("What's the weather like in Sydney...") through the
Vertex AI SDK and prints the agent's streamed response.

> **SDK freshness note:** `test.py` uses the module-level
> `vertexai.agent_engines.get()` + `async_stream_query()`, which still
> works. Newer SDK examples instead use a client instance —
> `client = vertexai.Client(...)` then `client.agent_engines.get(...)` /
> `agent.stream_query(...)`. Both patterns are valid as of this writing;
> see the [current reference](https://docs.cloud.google.com/agent-builder/agent-engine/use/adk)
> if you're adapting this for a future project.

## Teardown

```bash
./teardown.sh
```

Deletes the Agent Engine deployment and its auto-generated managed session
resource.

## Why this feels different from the other two runtimes

There's no image to build, no port to expose, no YAML to write -- *in this
demo's configuration*. The trade-off when you deploy from source like this
is control: Agent Platform owns the container, the scaling behavior, and
the serving stack. Compare this file count to `../cloud-run/` and
`../gke/` -- this is the only runtime directory here with no Dockerfile or
Kubernetes manifests, though that's a property of the source-deploy path
we picked, not of Agent Engine itself.
