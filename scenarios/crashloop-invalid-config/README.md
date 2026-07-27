# CrashLoopBackOff from invalid configuration

## Objective

Observe how a required but empty ConfigMap value causes deterministic startup
failure, then separate containment from permanent correction.

## Prerequisites

- The named kind cluster and base release are healthy (`make install smoke-test`).
- The current context is exactly `kind-reliability-lab`.

## Controlled fault

`make scenario-run SCENARIO=crashloop-invalid-config` upgrades the release with
an empty `APP_MESSAGE`. The process validates configuration, exits, and is
restarted by the kubelet. Re-running the command is safe.

## Expected symptoms

- The new rollout pod moves through `Error` into `CrashLoopBackOff`.
- The Deployment rollout stalls while old ready replicas continue serving
  because the rolling-update strategy does not remove them prematurely.
- Restart counts rise; availability should remain stable unless the old replicas
  are also lost.

## Expected metrics and events

- `kube_pod_container_status_restarts_total` increases.
- `kube_pod_container_status_waiting_reason{reason="CrashLoopBackOff"}` becomes 1.
- Pod events show `BackOff`; logs show `APP_MESSAGE must not be empty`.

## Diagnostic commands

```sh
kubectl -n reliability-lab get pods
kubectl -n reliability-lab describe pod -l app.kubernetes.io/name=reliability-api
kubectl -n reliability-lab logs -l app.kubernetes.io/name=reliability-api --previous
kubectl -n reliability-lab get events --sort-by=.lastTimestamp
```

## Immediate mitigation

Run `make scenario-cleanup SCENARIO=crashloop-invalid-config` to restore the last
known-good base values.

## Permanent remediation

Validate required configuration before promotion and reject empty values in the
delivery pipeline. Keep application startup validation so invalid releases fail
clearly instead of serving ambiguous behavior.

## Prevention controls

Use Helm schema validation, deployment smoke tests, and progressive delivery
with automated rollback on readiness failure.

## Cleanup procedure

Run `make scenario-cleanup SCENARIO=crashloop-invalid-config`. It is idempotent
and waits for the base Deployment to become ready.
