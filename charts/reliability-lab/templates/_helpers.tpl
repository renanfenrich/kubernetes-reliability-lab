{{- define "reliability-lab.name" -}}
reliability-api
{{- end }}

{{- define "reliability-lab.labels" -}}
app.kubernetes.io/name: {{ include "reliability-lab.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{- end }}

{{- define "reliability-lab.selectorLabels" -}}
app.kubernetes.io/name: {{ include "reliability-lab.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
