# Contributing

1. Update local `develop` from `origin/develop`.
2. Create one narrow branch using `feature/`, `fix/`, `chore/`, `docs/`,
   `test/`, `release/`, or `hotfix/`.
3. Read `AGENTS.md`, the architecture, and any affected runbook before editing.
4. Run `make validate`; run security and local-cluster checks when relevant.
5. Use a Conventional Commit and open a pull request into `develop`.

Do not apply repository manifests to an unknown cluster. Scenario pull requests
must include reversible fault injection, cleanup, signals, mitigation,
root-cause remediation, prevention, risks, and operational impact.
