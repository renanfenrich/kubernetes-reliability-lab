# Upgrade strategy

1. Review kind, Kubernetes, Helm add-on, Go, scanner, and image release notes.
2. Update one dependency class per pull request with exact versions.
3. Render and scan manifests, then recreate the disposable local cluster.
4. Install the base workload and observability; run smoke and both scenario
   runbooks including cleanup.
5. Record changed behavior, resource use, deprecations, and rollback steps.
6. Promote through `develop`, then a `release/*` branch to `main`.

Rollback means restoring the prior pinned version and recreating the local
cluster. Cluster state is disposable; no in-place control-plane rollback is
promised. Never reuse this procedure against an EKS cluster without a separate
environment-specific plan and approval.
