{{/* fullname */}}
{{- define "technical-test.fullname" -}}
{{- printf "%s" .Chart.Name -}}
{{- end -}}

{{- define "technical-test.labels" -}}
app: {{ include "technical-test.fullname" . }}
chart: {{ .Chart.Name }}-{{ .Chart.Version }}
release: {{ .Release.Name }}
heritage: {{ .Release.Service }}
{{- end -}}
