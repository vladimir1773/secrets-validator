{{/* Expand the chart name. */}}
{{- define "kubeseal-decryptor.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/* Create a default fully qualified app name. */}}
{{- define "kubeseal-decryptor.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/* Common labels. */}}
{{- define "kubeseal-decryptor.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | quote }}
app.kubernetes.io/name: {{ include "kubeseal-decryptor.name" . | quote }}
app.kubernetes.io/instance: {{ .Release.Name | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service | quote }}
{{- end -}}

{{/* Scope annotations for sealed-secrets. */}}
{{- define "kubeseal-decryptor.scopeAnnotations" -}}
{{- $scope := default "strict" .Values.scope -}}
{{- if eq $scope "namespace-wide" }}
sealedsecrets.bitnami.com/namespace-wide: "true"
{{- else if eq $scope "cluster-wide" }}
sealedsecrets.bitnami.com/cluster-wide: "true"
{{- else if ne $scope "strict" }}
{{- fail (printf "scope must be one of strict, namespace-wide, cluster-wide; got %q" $scope) -}}
{{- end -}}
{{- end -}}

{{/* Render one grouped SealedSecret. */}}
{{- define "kubeseal-decryptor.sealedSecret" -}}
{{- $root := .root -}}
{{- $name := .name -}}
{{- $type := .type -}}
{{- $encryptedData := .encryptedData -}}
apiVersion: bitnami.com/v1alpha1
kind: SealedSecret
metadata:
  name: {{ $name | quote }}
  namespace: {{ $root.Release.Namespace | quote }}
  labels:
{{ include "kubeseal-decryptor.labels" $root | indent 4 }}
{{- $scopeAnnotations := include "kubeseal-decryptor.scopeAnnotations" $root | trim }}
{{- if $scopeAnnotations }}
  annotations:
{{ $scopeAnnotations | indent 4 }}
{{- end }}
spec:
  encryptedData:
{{ toYaml $encryptedData | indent 4 }}
  template:
    metadata:
      name: {{ $name | quote }}
      namespace: {{ $root.Release.Namespace | quote }}
      labels:
{{ include "kubeseal-decryptor.labels" $root | indent 8 }}
    type: {{ $type | quote }}
{{- end -}}
