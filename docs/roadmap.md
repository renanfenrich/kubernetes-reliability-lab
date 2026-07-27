# Fault scenario roadmap

Implemented now:

1. CrashLoopBackOff from invalid configuration.
2. OOMKilled from a constrained memory limit.

Recommended next:

3. Readiness failure caused by a dependency-health mismatch. This adds a useful
   traffic-removal incident without introducing destructive node operations.

Future candidates, each delivered separately:

- CPU throttling and saturation
- Pod scheduling failure from impossible requests
- NetworkPolicy traffic denial
- Ingress routing regression
- Pod disruption and PDB behavior
- DNS resolution failure
- Image pull failure
- Node drain and replica placement
- Slow downstream dependency and timeout propagation
- Certificate expiration

No future scenario is implemented until it has an isolated fault mechanism,
observable signature, safe cleanup, and explicit scope review.
