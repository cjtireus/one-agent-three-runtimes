# Runtime 3: GKE, via Agent Sandbox

![Agent Sandbox isolation](../../images/sandbox-illustration.png)

The Kubernetes-native path -- but not a plain `Deployment`. This runtime uses
[Agent Sandbox on GKE](https://docs.cloud.google.com/kubernetes-engine/docs/concepts/machine-learning/agent-sandbox),
an open source, Kubernetes-SIG primitive purpose-built for hosting individual
agent workloads in dedicated, gVisor-isolated Pods -- while still using
plain Kubernetes Services and networking to reach them.

It runs the exact same container image as the Cloud Run runtime.

> **Why not Agent Substrate on GKE?** Google Cloud also ships
> [Agent Substrate on GKE](https://docs.cloud.google.com/kubernetes-engine/ai-ml/about-agent-substrate),
> a heavier actor-based runtime built for massive fleets of stateful,
> suspend/resume agents (think: millions of coding-assistant sessions). It
> requires a GKE *Standard* cluster (no Autopilot), a ~500 GiB persistent
> disk plus a PostgreSQL control plane, a Go toolchain to build its
> `kubectl ate` plugin, and gates every request behind an mTLS/SPIFFE
> ingress router that even Google's own demo can't curl directly without a
> second in-cluster client. That's the right tool for a fleet of long-lived
> agents that spend most of their time idle -- it's a lot of machinery for
> one simple demo agent. Agent Sandbox gives you the same "GKE-native agent
> primitive" story with one dedicated Pod per agent, works on Autopilot, and
> is reachable with a normal `kubectl` + `curl` workflow, which is why this
> repo uses it.

## Prerequisites

- `../../scripts/01-enable-apis.sh` has been run once
- The shared image has been built and pushed:
  `../../scripts/02-build-and-push-image.sh`
- `kubectl` installed locally

## Deploy

```bash
./deploy.sh
```

This chains together everything needed:

1. `00-create-cluster.sh` -- creates a GKE Autopilot cluster (skipped if it
   already exists)
2. `01-install-agent-sandbox.sh` -- installs the open source Agent Sandbox
   controller and CRDs (`Sandbox`, `SandboxTemplate`, `SandboxClaim`,
   `SandboxWarmPool`)
3. Grants the cluster's default Kubernetes service account
   `roles/aiplatform.user` via Workload Identity Federation for GKE, so the
   Pod can call Gemini
4. Applies `k8s/sandbox.yaml` (a `Sandbox` resource running our shared
   image, with the `runtimeClassName: gvisor` isolation and security
   settings Agent Sandbox requires) and `k8s/service.yaml` (a standard
   `LoadBalancer` Service)

## Test

```bash
./test.sh
```

Same three calls as the Cloud Run test script, against the Service's
external IP.

## Teardown

```bash
./teardown.sh          # removes the Sandbox + Service, leaves the cluster running
./teardown.sh --full    # also deletes the GKE cluster (the expensive part!)
```

## Why this feels different from the other two runtimes

This is the only runtime with two extra moving parts before you even get to
*your* agent: a cluster, and a controller running on top of it
(`agent-sandbox-system` namespace). Once both exist, though, `k8s/sandbox.yaml`
reads a lot like `../../agent/Dockerfile` -- the same image, the same port,
the same environment variables -- just inside a Kubernetes-flavored wrapper
with explicit CPU/memory limits and gVisor isolation spelled out.
