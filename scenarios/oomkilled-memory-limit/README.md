# OOMKilled from a constrained memory limit

## Objective

Observe container cgroup memory enforcement when startup allocation exceeds a
deliberately small limit.

## Prerequisites

- The named kind cluster and base release are healthy (`make install smoke-test`).
- The current context is exactly `kind-reliability-lab`.

## Controlled fault

`make scenario-run SCENARIO=oomkilled-memory-limit` asks the API to retain 96 MiB
while setting a 32 MiB container memory limit. The single scenario replica
should be terminated by the kernel. Re-running the command is safe.

## Expected symptoms

- The pod repeatedly restarts and may reach `CrashLoopBackOff`.
- `kubectl describe pod` reports last state `Terminated`, reason `OOMKilled`,
  commonly with exit code 137.
- The Service has no ready endpoint.

## Expected metrics and events

- `kube_pod_container_status_last_terminated_reason{reason="OOMKilled"}` becomes 1.
- Container restart counts increase.
- Working-set memory approaches the 32 MiB limit before termination when the
  scrape interval captures the short-lived process.

## Diagnostic commands

```sh
kubectl -n reliability-lab get pods
kubectl -n reliability-lab describe pod -l app.kubernetes.io/name=reliability-api
kubectl -n reliability-lab get events --sort-by=.lastTimestamp
kubectl -n reliability-lab get pod -l app.kubernetes.io/name=reliability-api \
  -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.containerStatuses[0].lastState.terminated.reason}{"\n"}{end}'
```

## Immediate mitigation

Run `make scenario-cleanup SCENARIO=oomkilled-memory-limit` to restore the base
allocation and memory limit.

## Permanent remediation

Profile the workload, remove unbounded allocation, set requests from observed
steady-state use, and set a tested limit with deliberate headroom.

## Prevention controls

Add memory load tests, alert on working-set saturation and OOM termination, and
review limit changes against profiling evidence.

## Cleanup procedure

Run `make scenario-cleanup SCENARIO=oomkilled-memory-limit`. It is idempotent
and waits for the base Deployment to become ready.
