# Optional EKS path (documentation only)

This repository does not provision or deploy to EKS. To adapt it later:

1. Create a separate infrastructure goal, account boundary, budget, and approval.
2. Choose an EKS version only after the support-policy validation suite passes.
3. Replace local image loading with a private, scanned, immutable ECR digest.
4. Use AWS Load Balancer Controller, managed DNS/TLS, and workload identity.
5. Select an EKS-compatible CNI policy model and managed metrics destinations.
6. Store all credentials and Alertmanager receivers in an approved secret store.
7. Add environment-specific capacity, disruption, rollback, backup, and cost plans.
8. Keep failure injection disabled until blast radius and cleanup are reviewed.

Do not run the local Makefile install or scenario targets against EKS; their
context guard intentionally accepts only `kind-reliability-lab`.
