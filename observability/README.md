# Local observability

`make observability-install` installs the pinned kube-prometheus-stack chart
into `observability`, then applies the ServiceMonitor, SLO burn-rate rule, and
Grafana dashboard. It includes Prometheus, Grafana, Alertmanager, and
kube-state-metrics while disabling node-exporter and large default rule and
dashboard bundles to conserve local resources.

Prometheus Operator uses inotify for configuration reloads. The install target
requires `fs.inotify.max_user_instances >= 512` and refuses to alter host kernel
settings. If the check fails, review and apply the printed `sudo sysctl` command
before retrying.

The default Alertmanager receiver intentionally discards notifications. This
keeps the public lab secret-free; add a local, uncommitted receiver only when
testing delivery.

Useful commands:

```sh
kubectl -n observability port-forward svc/observability-grafana 3000:80
kubectl -n observability port-forward svc/observability-kube-prometheus-prometheus 9090:9090
kubectl -n observability get prometheusrules,servicemonitors
```
