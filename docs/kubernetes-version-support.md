# Kubernetes version support

The executable local reference is pinned to kindest/node Kubernetes `v1.34.0`.
The Helm chart declares support only for Kubernetes 1.34.x until another minor
is exercised end to end.

A minor version becomes supported only after cluster creation, add-on install,
base smoke test, observability verification, both failure scenarios, cleanup,
and security validation pass. Review support quarterly and before Kubernetes
reaches upstream end of support. Remove a version only through a documented
upgrade pull request with migration and rollback notes.

EKS versions are not supported by this initial goal; the optional path is a
planning checklist only.
