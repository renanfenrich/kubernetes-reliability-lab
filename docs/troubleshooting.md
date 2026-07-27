# Troubleshooting decision tree

```mermaid
flowchart TD
    A[Request failed] --> B{Ingress responds?}
    B -->|No| C[Check ingress controller, host header, Ingress events]
    B -->|Yes| D{Service has endpoints?}
    D -->|No| E{Pods Ready?}
    D -->|Yes| F[Inspect API response, latency, and error metrics]
    E -->|Pending| G[Check requests, node capacity, scheduling events]
    E -->|CrashLoopBackOff| H[Read current and previous logs; inspect ConfigMap]
    E -->|OOMKilled| I[Compare working set, request, and memory limit]
    E -->|Probe failure| J[Call health endpoints from pod namespace]
    H --> K[Mitigate by restoring last known-good values]
    I --> K
    J --> K
    K --> L[Identify and correct root cause]
    L --> M[Add prevention control and verify cleanup]
```

Start with:

```sh
kubectl -n reliability-lab get deploy,pod,svc,ingress,hpa,pdb
kubectl -n reliability-lab get events --sort-by=.lastTimestamp
kubectl -n reliability-lab describe pod -l app.kubernetes.io/name=reliability-api
kubectl -n reliability-lab logs -l app.kubernetes.io/name=reliability-api --previous
```

Mitigation restores service quickly; it does not prove the cause is fixed.
Permanent remediation must explain why the failure occurred and add a control
that makes recurrence less likely or faster to detect.
