# Architecture

## Overview

The default environment is a named two-node kind cluster. A pinned local image
is loaded into the nodes and Helm installs two API replicas into the
`reliability-lab` namespace. Ingress NGINX provides the request boundary,
metrics-server powers the HPA, and a small kube-prometheus-stack installation
collects application and Kubernetes workload signals.

The API has no external dependency. Configuration comes from a ConfigMap;
startup rejects an empty message. Optional startup memory allocation exists
only to create a deterministic, controlled OOM scenario.

## Cluster request and signal flow

```mermaid
flowchart LR
    U[Local client] -->|Host: lab.local| P[Kind host port 8080]
    P --> I[Ingress NGINX]
    I --> S[ClusterIP Service]
    S --> A1[API pod]
    S --> A2[API pod]
    C[ConfigMap] --> A1
    C --> A2
    MS[metrics-server] --> H[HPA]
    H --> D[Deployment]
    SM[ServiceMonitor] --> PR[Prometheus]
    S -->|/metrics| PR
    KS[kube-state-metrics] --> PR
    PR --> G[Grafana dashboard]
    PR --> R[Burn-rate rule]
    R --> AM[Alertmanager]
```

## Reliability controls

- Startup, readiness, and liveness probes separate boot, traffic eligibility,
  and process health.
- Resource requests/limits, an HPA, two base replicas, and a PDB define local
  scheduling and disruption behavior.
- Default-deny NetworkPolicy allows only Ingress/Prometheus traffic and DNS.
- Scenario values are temporary Helm overrides; cleanup restores base values.

## Security boundaries

The workload runs as UID/GID 65532 with no service-account token, no Linux
capabilities, no privilege escalation, a read-only root filesystem, and
RuntimeDefault seccomp. RBAC is namespaced and intentionally grants no API
permissions. No workload uses host networking, host paths, or privileged mode.

## Operational boundaries

Scripts refuse cluster-changing commands unless the context is exactly
`kind-reliability-lab`. Cluster deletion targets only the fixed kind cluster
name. EKS is documentation-only.
