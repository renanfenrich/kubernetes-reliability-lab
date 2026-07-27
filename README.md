# Kubernetes Reliability Lab

A reproducible, local Kubernetes incident-response laboratory. It pairs a
small instrumented API with secure workload defaults, observability, and
controlled faults so an engineer can follow the full path from symptom to
signal, mitigation, root-cause remediation, and prevention.

This is not a manifest catalog. Each implemented failure has an expected
operational signature, diagnostic path, safe rollback, and prevention notes.

## Quick start

Prerequisites: Docker, kind, kubectl, Helm, kubeconform, curl, and enough local
capacity for a two-node cluster (approximately 4 CPUs and 6 GiB RAM when the
observability stack is enabled). Prometheus Operator also requires at least 512
host inotify instances; `make observability-install` checks this and prints the
reviewable host command when the kernel default is lower.

```sh
make prerequisites
make validate
make cluster-create
make install
make smoke-test
make observability-install
```

The Ingress is available at `http://lab.local:8080` after mapping `lab.local`
to `127.0.0.1`, or directly with:

```sh
curl --header 'Host: lab.local' http://127.0.0.1:8080/
```

Run exactly one controlled fault at a time:

```sh
make scenario-run SCENARIO=crashloop-invalid-config
make scenario-cleanup SCENARIO=crashloop-invalid-config

make scenario-run SCENARIO=oomkilled-memory-limit
make scenario-cleanup SCENARIO=oomkilled-memory-limit
```

Delete only the named local cluster with `make cluster-delete`.

## Repository map

- `cmd/api/`: dependency-free Go API, health endpoints, and Prometheus metrics
- `charts/reliability-lab/`: secure workload and reliability controls
- `cluster/`: pinned kind topology and local add-on values
- `observability/`: resource-conscious monitoring values, dashboard, and alert
- `scenarios/`: controlled faults and incident runbooks
- `docs/`: architecture, SLO, incident, upgrade, support, ADR, and roadmap docs
- `.codex/`: AI context, goal, prompt, checklist, and lesson structure

## Workflow and scope

Changes branch from updated `develop` using Gitflow prefixes: `feature/`,
`fix/`, `chore/`, `docs/`, `test/`, `release/`, and `hotfix/`. Delivery uses
Conventional Commits and pull requests into `develop`; releases merge through
`release/*` to `main`.

The local kind environment is the only executable target in this initial
slice. `docs/eks-path.md` is planning guidance, not provisioning automation.

## Validation

`make validate` runs application formatting/vetting, tests, Helm lint, and
rendered-manifest validation. `make security-scan` scans the repository,
configuration, and built image. `make sbom` writes an SPDX JSON SBOM under
ignored `build/`.

See [architecture](docs/architecture.md), [troubleshooting](docs/troubleshooting.md),
and [SLI/SLO definitions](docs/sli-slo.md).
