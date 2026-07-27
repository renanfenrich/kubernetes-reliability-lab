# Current goal

Create the initial, reproducible Kubernetes reliability laboratory on local kind.

The initial slice contains the repository and AI harness, a small API, a secure
Helm workload, resource-conscious observability, validation automation, and two
controlled scenarios: invalid-configuration CrashLoopBackOff and constrained-
memory OOMKilled.

EKS provisioning, production deployment, and additional fault scenarios are
explicitly out of scope.
