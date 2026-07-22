{{/*
# @req SCI-HELM-006
Shared naming and label helpers for the sdd-navigator umbrella chart.
*/}}

{{- define "sdd-navigator.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "sdd-navigator.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name (include "sdd-navigator.name" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{- define "sdd-navigator.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "sdd-navigator.labels" -}}
app.kubernetes.io/name: {{ include "sdd-navigator.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ include "sdd-navigator.chart" . }}
{{- end -}}

{{- define "sdd-navigator.selectorLabels" -}}
app.kubernetes.io/name: {{ include "sdd-navigator.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "sdd-navigator.api.fullname" -}}
{{- printf "%s-api" .Release.Name -}}
{{- end -}}

{{- define "sdd-navigator.frontend.fullname" -}}
{{- printf "%s-frontend" .Release.Name -}}
{{- end -}}
