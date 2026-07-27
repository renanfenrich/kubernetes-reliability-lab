# Architecture context

The lab runs on the dedicated local kind cluster `reliability-lab`. The
`reliability-lab` namespace contains a stateless Go API installed by Helm.
Ingress NGINX handles local requests; Prometheus Operator resources scrape the
API and Kubernetes workload metrics. See `docs/architecture.md` before changing
runtime resources.
