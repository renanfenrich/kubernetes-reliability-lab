# ADR 0002: Use Helm for workload composition

- Status: Accepted
- Date: 2026-07-27

## Context

Scenarios need reversible changes to configuration, resources, replica count,
and autoscaling without copying complete manifests.

## Decision

Use one small Helm chart with base values and scenario-specific values files.
Use `helm upgrade --install` for both fault injection and cleanup.

## Consequences

Rendered output must be validated because templates add a generation step.
Helm release history gives a useful diagnostic trail. Kustomize would avoid
templating but requires more patch structure for the current scenario
parameters; revisit if overlays become easier to reason about than values.
