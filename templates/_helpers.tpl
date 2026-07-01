{{/* Make a value safe for Kubernetes DNS-style resource names. */}}
{{- define "kubeseal-decryptor.dnsName" -}}
{{- $name := lower . -}}
{{- $name = regexReplaceAll "[^a-z0-9.-]+" $name "-" -}}
{{- $name = regexReplaceAll "^[^a-z0-9]+" $name "" -}}
{{- $name = regexReplaceAll "[^a-z0-9]+$" $name "" -}}
{{- $name | trunc 253 | trimSuffix "-" | trimSuffix "." -}}
{{- end -}}

{{/* Expand the chart name. */}}
{{- define "kubeseal-decryptor.name" -}}
{{- include "kubeseal-decryptor.dnsName" (default .Chart.Name .Values.nameOverride) | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/* Create a default fully qualified app name. */}}
{{- define "kubeseal-decryptor.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- include "kubeseal-decryptor.dnsName" .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := include "kubeseal-decryptor.name" . -}}
{{- $releaseName := include "kubeseal-decryptor.dnsName" .Release.Name -}}
{{- if contains $name $releaseName -}}
{{- $releaseName | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- include "kubeseal-decryptor.dnsName" (printf "%s-%s" $releaseName $name) | trunc 63 | trimSuffix "-" -}}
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
{{- if $scopeAnnotations }}
      annotations:
{{ $scopeAnnotations | indent 8 }}
{{- end }}
    type: {{ $type | quote }}
{{- end -}}
