# Failure scenario framework

Every scenario is an isolated Helm values override plus a runbook containing
the objective, prerequisites, controlled fault, symptoms, signals, diagnostics,
mitigation, remediation, prevention, and cleanup.

Only these scenarios are implemented in the initial slice:

- `crashloop-invalid-config`
- `oomkilled-memory-limit`

Run one with `make scenario-run SCENARIO=<name>` and always restore the base
release with `make scenario-cleanup SCENARIO=<name>`.
