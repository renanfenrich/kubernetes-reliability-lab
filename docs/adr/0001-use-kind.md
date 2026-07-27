# ADR 0001: Use kind for the default local cluster

- Status: Accepted
- Date: 2026-07-27

## Context

The lab needs reproducible multi-node Kubernetes, image loading, disposable
clusters, and CI-friendly configuration without cloud cost.

## Decision

Use kind with a pinned node image and fixed cluster name. Guard all mutations by
checking for context `kind-reliability-lab`.

## Consequences

Docker is required and local capacity is finite. kind is not an EKS behavior
emulator, so cloud integrations remain out of scope. k3d remains a reasonable
future alternative if startup speed or lower resource use becomes more
important than matching this repository's current automation.
