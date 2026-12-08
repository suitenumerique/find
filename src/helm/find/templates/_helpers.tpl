{{/*
Expand the name of the chart.
*/}}
{{- define "find.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "find.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "find.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create version.
*/}}
{{- define "find.version" -}}
{{- printf "%s-%s" .Chart.Version .Chart.AppVersion | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
find.labels
*/}}
{{- define "find.labels" -}}
helm.sh/chart: {{ include "find.chart" . }}
{{ include "find.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "find.selectorLabels" -}}
app.kubernetes.io/name: {{ include "find.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
transform dictionary of environment variables
Usage : {{ include "find.env.transformDict" .Values.envVars }}

Example:
envVars:
  # Using simple strings as env vars
  ENV_VAR_NAME: "envVar value"
  # Using a value from a configMap
  ENV_VAR_FROM_CM:
    configMapKeyRef:
      name: cm-name
      key: "key_in_cm"
  # Using a value from a secret
  ENV_VAR_FROM_SECRET:
    secretKeyRef:
      name: secret-name
      key: "key_in_secret"
*/}}
{{- define "find.env.transformDict" -}}
{{- range $key, $value := . }}
- name: {{ $key | quote }}
{{- if $value | kindIs "map" }}
  valueFrom: {{ $value | toYaml | nindent 4 }}
{{- else }}
  value: {{ $value | quote }}
{{- end }}
{{- end }}
{{- end }}


{{/*
find env vars
*/}}
{{- define "find.common.env" -}}
{{- $topLevelScope := index . 0 -}}
{{- $workerScope := index . 1 -}}
{{- include "find.env.transformDict" $workerScope.envVars -}}
{{- end }}

{{/*
Common labels

Requires array with top level scope and component name
*/}}
{{- define "find.common.labels" -}}
{{- $topLevelScope := index . 0 -}}
{{- $component := index . 1 -}}
{{- include "find.labels" $topLevelScope }}
app.kubernetes.io/component: {{ $component }}
{{- end }}

{{/*
Common selector labels

Requires array with top level scope and component name
*/}}
{{- define "find.common.selectorLabels" -}}
{{- $topLevelScope := index . 0 -}}
{{- $component := index . 1 -}}
{{- include "find.selectorLabels" $topLevelScope }}
app.kubernetes.io/component: {{ $component }}
{{- end }}

{{- define "find.probes.abstract" -}}
{{- if .exec -}}
exec:
{{- toYaml .exec | nindent 2 }}
{{- else if .tcpSocket -}}
tcpSocket:
{{- toYaml .tcpSocket | nindent 2 }}
{{- else -}}
httpGet:
  path: {{ .path }}
  port: {{ .targetPort }}
{{- end }}
initialDelaySeconds: {{ .initialDelaySeconds | eq nil | ternary 0 .initialDelaySeconds }}
timeoutSeconds: {{ .timeoutSeconds | eq nil | ternary 1 .timeoutSeconds }}
{{- end }}

{{/*
Full name for the backend

Requires top level scope
*/}}
{{- define "find.backend.fullname" -}}
{{ include "find.fullname" . }}-backend
{{- end }}

{{/*
Full name for the webrtc

Requires top level scope
*/}}
{{- define "find.webrtc.fullname" -}}
{{ include "find.fullname" . }}-webrtc
{{- end }}

{{/*
Usage : {{ include "find.secret.dockerconfigjson.name" (dict "fullname" (include "find.fullname" .) "imageCredentials" .Values.path.to.the.image1) }}
*/}}
{{- define "find.secret.dockerconfigjson.name" }}
{{- if (default (dict) .imageCredentials).name }}{{ .imageCredentials.name }}{{ else }}{{ .fullname | trunc 63 | trimSuffix "-" }}-dockerconfig{{ end -}}
{{- end }}

{{/*
Usage : {{ include "find.secret.dockerconfigjson" (dict "fullname" (include "find.fullname" .) "imageCredentials" .Values.path.to.the.image1) }}
*/}}
{{- define "find.secret.dockerconfigjson" }}
{{- if .imageCredentials -}}
apiVersion: v1
kind: Secret
metadata:
  name: {{ template "find.secret.dockerconfigjson.name" (dict "fullname" .fullname "imageCredentials" .imageCredentials) }}
  annotations:
    "helm.sh/hook": pre-install,pre-upgrade
    "helm.sh/hook-weight": "-5"
    "helm.sh/hook-delete-policy": before-hook-creation
type: kubernetes.io/dockerconfigjson
data:
  .dockerconfigjson: {{ template "find.secret.dockerconfigjson.data" .imageCredentials }}
{{- end -}}
{{- end }}

{{/*
Whether an envConfigMaps/envSecrets entry is consumed by one of the given
components: no components listed on a ConfigMap entry means all of them; a
Secret entry must list some (or the wildcard "*"), so a forgotten list fails
the install instead of spreading the secret to every workload. Malformed
entries are refused by name only, never with their values.

Usage: {{ if eq (include "find.envConfig.consumedBy" (dict "entry" $entry "components" (list "backend") "name" "envSecrets.app")) "true" }}
*/}}
{{- define "find.envConfig.consumedBy" -}}
{{- $known := list "backend" -}}
{{- $name := .name | default "entry" -}}
{{- $entry := .entry -}}
{{- $components := list -}}
{{- if $entry }}
{{- if not (kindIs "map" $entry) }}
{{- fail (printf "%s: an entry is a map of settings, or null to drop it" $name) }}
{{- end }}
{{- if hasKey $entry "components" }}
{{- if not (kindIs "slice" $entry.components) }}
{{- fail (printf "%s: components is a list of component names" $name) }}
{{- end }}
{{- end }}
{{- $components = $entry.components | default list }}
{{- if and (not $components) (hasPrefix "envSecrets." $name) }}
{{- fail (printf "%s: list the components that must receive this Secret, or the wildcard \"*\" for all of them; a Secret naming none would reach every workload" $name) }}
{{- end }}
{{- range $components }}
{{- if and (ne (printf "%v" .) "*") (not (has . $known)) }}
{{- fail (printf "%s: %q is not a component, pick among %s or \"*\"" $name (printf "%v" .) (join ", " $known)) }}
{{- end }}
{{- end }}
{{- end }}
{{- if not $entry -}}
{{- false -}}
{{- else if not $components -}}
{{- true -}}
{{- else if has "*" $components -}}
{{- true -}}
{{- else -}}
{{- $match := false -}}
{{- range $wanted := $.components -}}
{{- if has $wanted $components -}}
{{- $match = true -}}
{{- end -}}
{{- end -}}
{{- $match -}}
{{- end -}}
{{- end }}

{{/*
The name of the ConfigMap of an entry: the existing one when named, the
`<fullname>-env-<key>` the chart creates otherwise. The "-env-" segment keeps
generated names clear of the Secrets the chart creates itself (htaccess,
dockerconfig). The fullname is truncated first so the key always survives,
whatever the length of the fullname; the key itself is limited to 57
characters, below which two of them could share the whole name, and to the
characters a Kubernetes resource name may hold, so the API server cannot
refuse what the template happily rendered.

Usage: {{ include "find.envConfigMap.name" (dict "root" $ "key" $key "entry" $entry) }}
*/}}
{{- define "find.envConfigMap.name" -}}
{{- $existing := .entry.existingConfigMap | default "" -}}
{{- if $existing -}}
{{- $existing -}}
{{- else -}}
{{- $key := printf "%v" .key -}}
{{- if not (regexMatch "^[a-z0-9]([-a-z0-9.]*[a-z0-9])?$" $key) -}}
{{- fail (printf "envConfigMaps.%s: entry names must be lower-case alphanumeric characters, '-' or '.', and start and end with a letter or digit" $key) -}}
{{- end -}}
{{- if gt (len $key) 57 -}}
{{- fail (printf "envConfigMaps.%s: entry names are limited to 57 characters, the Kubernetes resource names being limited to 63" $key) -}}
{{- end -}}
{{- $max := int (max 1 (sub 58 (len $key))) -}}
{{- printf "%s-env-%s" (include "find.fullname" .root | trunc $max | trimSuffix "-") $key -}}
{{- end -}}
{{- end }}

{{/*
The name of the Secret of an entry, same rules as "find.envConfigMap.name".

Usage: {{ include "find.envSecret.name" (dict "root" $ "key" $key "entry" $entry) }}
*/}}
{{- define "find.envSecret.name" -}}
{{- $existing := .entry.existingSecret | default "" -}}
{{- if $existing -}}
{{- $existing -}}
{{- else -}}
{{- $key := printf "%v" .key -}}
{{- if not (regexMatch "^[a-z0-9]([-a-z0-9.]*[a-z0-9])?$" $key) -}}
{{- fail (printf "envSecrets.%s: entry names must be lower-case alphanumeric characters, '-' or '.', and start and end with a letter or digit" $key) -}}
{{- end -}}
{{- if gt (len $key) 57 -}}
{{- fail (printf "envSecrets.%s: entry names are limited to 57 characters, the Kubernetes resource names being limited to 63" $key) -}}
{{- end -}}
{{- $max := int (max 1 (sub 58 (len $key))) -}}
{{- printf "%s-env-%s" (include "find.fullname" .root | trunc $max | trimSuffix "-") $key -}}
{{- end -}}
{{- end }}

{{/*
The envFrom of a component: the ConfigMaps and Secrets it consumes, the
ConfigMaps first then the Secrets, each by entry name; when two share a key
the last reference wins, and the inline `envVars` still win over all of them.
Renders nothing when there is no ref at all.

Usage: {{ include "find.envConfig.envFrom" (dict "root" $ "components" (list "backend")) }}
*/}}
{{- define "find.envConfig.envFrom" -}}
{{- $root := .root -}}
{{- $components := .components -}}
{{- $refs := list -}}
{{- range $key, $entry := ($root.Values.envConfigMaps | default dict) }}
{{- if eq (include "find.envConfig.consumedBy" (dict "name" (printf "envConfigMaps.%s" $key) "entry" $entry "components" $components)) "true" }}
{{- $refs = append $refs (dict "configMapRef" (dict "name" (include "find.envConfigMap.name" (dict "root" $root "key" $key "entry" $entry)))) }}
{{- end }}
{{- end }}
{{- range $key, $entry := ($root.Values.envSecrets | default dict) }}
{{- if eq (include "find.envConfig.consumedBy" (dict "name" (printf "envSecrets.%s" $key) "entry" $entry "components" $components)) "true" }}
{{- $refs = append $refs (dict "secretRef" (dict "name" (include "find.envSecret.name" (dict "root" $root "key" $key "entry" $entry)))) }}
{{- end }}
{{- end }}
{{- if $refs -}}
{{- toYaml $refs -}}
{{- end -}}
{{- end }}

{{/*
Checksum of the environment sources a component consumes, to put in the
`checksum/environment` annotation of the pods reading them: `envFrom` is read
once at container start, so without this an upgrade changing the `data` or
`stringData` of a chart-created ConfigMap or Secret would update the object
without rolling the pods, which would keep the old values. Renders nothing
when the component consumes nothing the chart creates: the content of an
`existingConfigMap`/`existingSecret` is invisible from here, restarting its
consumers on change is outside of the release.

Usage: {{ with (include "find.envConfig.checksum" (dict "root" $ "components" (list "backend"))) }}
*/}}
{{- define "find.envConfig.checksum" -}}
{{- $root := .root -}}
{{- $components := .components -}}
{{- $sources := dict -}}
{{- range $key, $entry := ($root.Values.envConfigMaps | default dict) }}
{{- if eq (include "find.envConfig.consumedBy" (dict "name" (printf "envConfigMaps.%s" $key) "entry" $entry "components" $components)) "true" }}
{{- if not ($entry.existingConfigMap | default "") }}
{{- $_ := set $sources (printf "configMaps/%s" $key) (dict "data" ($entry.data | default dict)) -}}
{{- end }}
{{- end }}
{{- end }}
{{- range $key, $entry := ($root.Values.envSecrets | default dict) }}
{{- if eq (include "find.envConfig.consumedBy" (dict "name" (printf "envSecrets.%s" $key) "entry" $entry "components" $components)) "true" }}
{{- if not ($entry.existingSecret | default "") }}
{{- $_ := set $sources (printf "secrets/%s" $key) (dict "data" ($entry.data | default dict) "stringData" ($entry.stringData | default dict)) -}}
{{- end }}
{{- end }}
{{- end }}
{{- if $sources -}}
{{- toYaml $sources | sha256sum -}}
{{- end -}}
{{- end }}
