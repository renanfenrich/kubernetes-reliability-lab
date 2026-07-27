# Incident severity model

| Severity | User impact | Response target | Example |
|---|---|---|---|
| SEV-1 | Complete or unsafe service loss | Immediate, continuous coordination | All replicas unavailable with no workaround |
| SEV-2 | Major degradation or material SLO burn | Respond within 15 minutes | Sustained high errors or repeated OOMs |
| SEV-3 | Limited degradation, workaround available | Respond in business hours | One replica unhealthy; redundancy intact |
| SEV-4 | No current user impact | Planned follow-up | Alert tuning or preventive hardening |

The incident commander may raise severity as impact or uncertainty grows.
Mitigation is the first objective; root-cause analysis and permanent remediation
follow after the service is stable. Scenario exercises never justify touching a
shared or production cluster.
