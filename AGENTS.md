# Agent operating rules

## Before changing the repository

- Read `GOAL.md`, `docs/architecture.md`, relevant ADRs, and scenario runbooks.
- Start from updated `develop` on a dedicated Gitflow branch.
- Keep changes inside the active goal and preserve unrelated work.

## Cluster safety

- Use the named local kind cluster `reliability-lab` by default.
- Never apply manifests unless the current context is exactly `kind-reliability-lab`.
- Do not target an unknown, shared, staging, or production cluster.
- Keep faults namespace-scoped, controlled, reversible, and cleaned up.
- Never use privileged workloads, host networking, host paths, or committed secrets.

## Engineering and reporting

- Document expected symptoms, signals, mitigation, remediation, prevention, and cleanup.
- Treat immediate mitigation and root-cause remediation as different actions.
- Validate application code, YAML, rendered Helm manifests, and container posture.
- Report assumptions, validation evidence, risks, and operational impact.
- Use Conventional Commits and deliver through a pull request to `develop`.
