# Helm Chart Design & Authoring Guide

## Scope and source of truth

- Use this guide for portable Helm chart authoring across repositories, platforms, and application types.
- Reuse an existing shared library or chart convention when the repository provides one. Do not copy a second implementation of naming, labels, images, capabilities, resources, ingress, affinity, storage, or security compatibility logic.
- Treat rendered Kubernetes YAML as the contract. Keep template logic readable enough to audit from source.
- Follow the repository's license, header, release, test, and documentation policies. Do not assume a particular vendor, registry, helper library, or CI system.

## 1. Chart and directory organization

- Create one chart in the repository's established chart root using lowercase, hyphenated names.
- Keep `Chart.yaml`, `values.yaml`, `templates/`, and `.helmignore`. Add `Chart.lock`, `values.schema.json`, `README.md`, `CHANGELOG.md`, and test fixtures when repository policy or chart complexity requires them.
- Put one resource family in each descriptive template file: `service.yaml`, `configmap.yaml`, `secret.yaml`, `ingress.yaml`, `pdb.yaml`, `networkpolicy.yaml`, `servicemonitor.yaml`, `hpa.yaml`, `vpa.yaml`, and similar files.
- Put shared named templates in `_helpers.tpl`; put reusable helper groups in additional underscore-prefixed files such as `_init_containers.tpl` or `_config.tpl`.
- Group component-specific resources in template subdirectories when a chart has multiple independently configurable components. Use role-based names such as `server/`, `worker/`, `controller/`, `agent/`, or `ui/`.
- Keep optional arbitrary manifests behind one documented value such as `extraDeploy` only when the chart needs that escape hatch; render each item as a separate YAML document.
- Keep post-install guidance in `templates/NOTES.txt` when users need access commands, credentials lookup, migration notes, or operational warnings.
- Declare dependencies in `Chart.yaml`; commit `Chart.lock` when the repository commits dependency lockfiles. Use a stable repository URL and explicit version constraints.
- Keep environment-specific configuration outside the chart unless the repository has an established override layout. Prefer supplied `--values` files or release automation over chart-local environment trees.
- Preserve existing repository conventions over this default layout. Do not add a test framework, values-file hierarchy, or helper library solely to match this guide.

### Golden Example: `Chart.yaml`

```yaml
apiVersion: v2
name: my-app
description: Deploy my application on Kubernetes.
type: application
version: 1.2.0
appVersion: "3.4.5"
dependencies:
- name: shared-library
  repository: oci://registry.example.com/charts
  version: 1.x.x
  condition: shared-library.enabled
```

## 2. `values.yaml` architecture

- Start with the repository-required header, then organize values with clear section headings.
- Use one key convention consistently. Lower camelCase is a portable default: `imagePullSecrets`, `existingConfigMap`, `containerSecurityContext`, and `extraEnvVars`. Use lowercase resource names and hyphens only in Kubernetes object names.
- Document every public value immediately above it. Use the repository's metadata format when a README/schema generator consumes it; otherwise write plain comments that state type, default, valid values, precedence, and whether templates are evaluated.
- Preserve a predictable section order: global overrides when needed, common parameters, diagnostics, component parameters, images, credentials/configuration, workload, service/networking, persistence, metrics, autoscaling, RBAC/security, and extra objects.
- Nest values by component (`server`, `worker`, `controller`, `agent`, `ui`) rather than flattening component-specific settings.
- Add a `global` section only for values intentionally shared across this chart and its dependencies, such as image registry, pull secrets, storage class, or compatibility settings. Do not force unrelated values into `global`.
- Use empty strings, empty maps, and empty lists to disable optional behavior without emitting invalid manifests. Use explicit booleans for feature gates.
- Provide safe defaults appropriate to the application: non-rolling image references, `IfNotPresent` pull policy, conservative probes, security contexts, and no unnecessary public exposure.
- Offer explicit `resources` for production overrides. Add a preset mechanism only when the chart has a real need for reusable sizing defaults; let explicit resources win.
- Pair generated credentials/configuration with `existingSecret`, `existingConfigMap`, and key-name values. State precedence in comments and never render secret material into ordinary values or notes.
- Represent probes as `enabled` plus timing fields, and provide custom probe objects only when consumers need to replace the default probe shape.
- Use block scalars for application configuration and script content; use lists/maps for Kubernetes-native structures.

### Golden Example: `values.yaml`

```yaml
## Global values shared by chart components
global:
  imageRegistry: ""
  imagePullSecrets: []
## Common chart parameters
nameOverride: ""
fullnameOverride: ""
commonLabels: {}
commonAnnotations: {}
## Application image
image:
  registry: registry.example.com
  repository: example/my-app
  tag: "3.4.5"
  digest: ""
  pullPolicy: IfNotPresent
  pullSecrets: []
```

## 3. Helpers and naming

- Name chart-local helpers `<chart>.<purpose>` or `<chart>.<component>.<purpose>`; use the namespace required by an existing shared library when one is present.
- Define and use helpers for `name`, `fullname`, `namespace` when the chart supports overrides. Truncate generated names to 63 characters and remove trailing hyphens before using them in Kubernetes name fields.
- Define `labels` and `selectorLabels` separately. Put only stable identity labels in `selectorLabels`; never put arbitrary user labels in immutable selectors.
- Define `serviceAccountName` with this behavior: honor an explicit name; otherwise use the generated component fullname when creating a service account; otherwise use `default`.
- Define one image helper per component or one generic image helper. Resolve registry, repository, tag, and digest in one place; make digest take precedence over tag.
- Define one pull-secret helper that combines global and component secrets, removes duplicates, and renders them once per pod.
- Resolve user-supplied names and paths with `tpl` only when values are documented as templatable. Use `toYaml` for ordinary maps/lists and `include` for reusable rendered output.
- Use `include` when piping helper output through `nindent`, `toYaml`, `sha256sum`, or another function. Use `template` for direct insertion where no pipeline is needed.
- Keep validation helpers in `_helpers.tpl` or a dedicated validation file; aggregate related messages and fail once with a clear heading.

### Golden Example: `_helpers.tpl`

```gotemplate
{{- define "myapp.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{- define "myapp.serviceAccountName" -}}
{{- if .Values.serviceAccount.create -}}
{{ default (include "myapp.fullname" .) .Values.serviceAccount.name }}
{{- else -}}
{{ default "default" .Values.serviceAccount.name }}
{{- end -}}
{{- end -}}
```

### Golden Example: labels and selectors

```gotemplate
{{- define "myapp.selectorLabels" -}}
app.kubernetes.io/name: {{ default .Chart.Name .Values.nameOverride }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "myapp.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{ include "myapp.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- with .Chart.AppVersion }}
app.kubernetes.io/version: {{ . | quote }}
{{- end -}}
{{- end -}}
```

## 4. Go templating and readability

- Start resource templates with the repository-required header and use `{{-`/`-}}` at file and block boundaries to suppress accidental blank lines. Keep YAML structure visible; do not trim whitespace inside content where it changes block output.
- Prefer `include ... | nindent N` when inserting rendered YAML under a key. Use `indent` only when the value already contains the required leading newline or when preserving an existing block layout.
- Put the key and helper on one line for nested YAML: `labels: {{- include "myapp.labels" . | nindent 4 }}` and `resources: {{- toYaml .Values.resources | nindent 12 }}`.
- Guard optional sections with short `if` blocks. Use `with` for a single optional object, `range` for lists/maps, and `else if` for mutually exclusive defaults.
- Save repeated or merged values in local variables such as `$podLabels`, `$annotations`, `$configuration`, and `$needsVolumePermissions` before rendering.
- Render ordinary user-provided structures with `toYaml`; use `tpl` plus `toYaml` only when the value is explicitly documented to contain templates.
- Use `omit` to remove control-only keys such as `enabled` before rendering a Kubernetes probe object.
- Keep complex conditionals at the resource boundary. Move reusable logic into a named helper instead of nesting application logic through several manifest levels.
- Quote names, booleans, and values that may be parsed ambiguously; leave native integers unquoted when Kubernetes expects an integer.
- Separate YAML documents with `---` when iterating arbitrary manifests.

## 5. Kubernetes manifest conventions

### Metadata, selectors, and annotations

- Use stable Kubernetes API versions by default. Gate an API version through `.Capabilities` or a helper only when the chart supports multiple Kubernetes versions.
- Set `metadata.name` and `metadata.namespace` through helpers. Add Kubernetes recommended labels plus a stable component label and, where useful, `app.kubernetes.io/part-of`.
- Use `selectorLabels` for immutable selectors. Put only stable identity labels in selectors; never copy arbitrary user labels into selectors.
- Merge component annotations with chart-wide annotations before rendering. Define precedence explicitly and keep user overrides predictable.
- Add pod-template checksum annotations for every generated ConfigMap, Secret, or provider file whose change must roll pods: `checksum/config`, `checksum/secret`, and similar names. Skip checksums for externally managed objects when the chart does not render their content.

### Workloads

- Select `Deployment`, `StatefulSet`, or `DaemonSet` from explicit values only when the application supports those modes. Use the matching strategy field: `strategy` for Deployment and `updateStrategy` for StatefulSet/DaemonSet.
- Render service accounts through a helper and set `automountServiceAccountToken` explicitly.
- Render global/component image pull secrets with one helper. Resolve image names in one place and honor digest over tag.
- Render optional affinity, node selectors, tolerations, topology spread constraints, host aliases, priority class, scheduler, and termination grace period only when configured.
- Render pod and container security contexts through a shared compatibility helper when the platform requires adaptations; otherwise render the configured contexts directly.
- Keep `resources` explicit when supplied. If a chart provides presets, render a preset only when no explicit resources are present and the preset is not `none`.
- Disable probes and replace command/args in diagnostic mode only when that mode is intentionally supported. Otherwise prefer a custom probe when provided, then render the default enabled probe.
- Use `emptyDir` subpaths for writable temporary directories when the image expects them; mount persistent data separately and read-only configuration/secret volumes where possible.

### Services, ingress, configuration, and secrets

- Use named container ports and target service ports by name instead of duplicating port numbers.
- Emit LoadBalancer/NodePort-only fields only for those service types; emit ClusterIP-only fields only for ClusterIP.
- Render Ingress backends through a helper when API-version differences exist; render hostname values with `tpl` only when documented as templatable.
- Gate ConfigMaps, Secrets, Ingresses, monitors, autoscalers, and policies on explicit `enabled` or existing-resource values.
- Prefer existing-resource switches over copying secret/configuration contents into multiple manifests. Use `required` for values needed by an enabled feature.
- Keep generated application configuration in a ConfigMap/Secret and mount it; checksum it in pod metadata when it affects runtime.

### Golden Example: workload skeleton

```gotemplate
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "myapp.fullname" . }}
  namespace: {{ .Release.Namespace | quote }}
  labels: {{- include "myapp.labels" . | nindent 4 }}
    app.kubernetes.io/component: app
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels: {{- include "myapp.selectorLabels" . | nindent 6 }}
      app.kubernetes.io/component: app
  template:
    metadata:
      annotations:
        checksum/config: {{ include (print $.Template.BasePath "/configmap.yaml") . | sha256sum }}
```

### Golden Example: resources and probes

```gotemplate
          {{- if .Values.resources }}
          resources: {{- toYaml .Values.resources | nindent 12 }}
          {{- else if ne .Values.resourcesPreset "none" }}
          resources: {{- include "myapp.resourcesPreset" (dict "type" .Values.resourcesPreset) | nindent 12 }}
          {{- end }}
          {{- if not .Values.diagnosticMode.enabled }}
          {{- if .Values.customReadinessProbe }}
          readinessProbe: {{- toYaml .Values.customReadinessProbe | nindent 12 }}
          {{- else if .Values.readinessProbe.enabled }}
          readinessProbe: {{- toYaml (omit .Values.readinessProbe "enabled") | nindent 12 }}
          {{- end }}
          {{- end }}
```

## 6. Validation, documentation, and release hygiene

- Add `values.schema.json` when the chart exposes meaningful type, enum, or required-value validation; keep it aligned with `values.yaml`.
- Validate cross-field constraints in named helpers or schema rules and fail during rendering with actionable messages.
- Generate chart parameter tables from `values.yaml` metadata only when repository tooling supports it; otherwise keep README configuration documentation synchronized manually.
- Include `NOTES.txt` when users need post-install access or operational instructions. Keep credentials out of notes unless retrieving them through a safe cluster command is necessary.
- Bump chart `version` for every chart change using SemVer. Set `appVersion` to the application version when the chart tracks one; do not couple it to chart version.
- Keep dependency lockfiles synchronized after dependency changes when the repository commits them.
- Use immutable image tags or digests by default. Surface rolling-tag or modified-image warnings rather than silently accepting drift.
- Run the repository's established lint, render, schema, unit, integration, and security checks. Do not replace project checks with a generic command that does not exercise the chart.

## 7. Anti-patterns to avoid

- Hardcode release names, namespaces, image strings, service-account names, API versions, or selectors when a helper or documented value should control them.
- Reimplement a shared library's naming, labels, image resolution, capability detection, resource handling, ingress compatibility, or security adaptation.
- Put arbitrary custom labels in selectors; selectors are immutable and must remain stable.
- Emit optional empty objects, empty lists, or fields invalid for the selected Kubernetes resource or service mode.
- Embed secrets directly in pod environment values when a Secret reference or password-file mount is available.
- Use rolling image tags as production defaults, or let digest/tag precedence differ between components.
- Hide substantial business logic in one-line pipelines, deeply nested `if` blocks, or repeated inline expressions. Name the decision and move reusable logic to a helper.
- Use `tpl` on every value or on fixed chart text. Evaluate only documented templatable values.
- Use `indent` and `nindent` interchangeably without checking rendered YAML; whitespace errors are manifest errors.
- Add environment override trees, test conventions, or dependencies that the repository does not support. Match the host project's tooling and release process.
- Make every chart expose `global`, diagnostic mode, resource presets, or every optional Kubernetes resource. Add each interface only when the chart's consumers need it.

## Generation checklist

- [ ] Chart directory follows repository naming and layout conventions; required metadata, values, templates, documentation, lock, schema, and test files are present.
- [ ] `Chart.yaml` declares `apiVersion: v2`, chart `name`, description, SemVer `version`, application metadata when applicable, and valid dependency constraints.
- [ ] Every new template follows the repository header/license policy and uses descriptive filenames; component resources live in component subdirectories when needed.
- [ ] `values.yaml` uses one key convention, predictable sections, documented types/defaults/precedence, safe defaults, explicit feature gates, and only necessary global values.
- [ ] Names, namespaces, labels, selectors, images, pull secrets, API versions, resources, affinities, ingress backends, and security contexts use helpers or existing shared libraries consistently.
- [ ] Optional objects are gated; existing Secrets/ConfigMaps are honored; enabled features fail clearly when required values are absent.
- [ ] Workloads set stable selectors, component labels, service-account behavior, security contexts, resources, named ports, probes, and checksum annotations for generated runtime configuration.
- [ ] User-provided YAML is rendered with the correct `toYaml`/`tpl` strategy; `tpl` appears only on documented templatable values.
- [ ] README, schema, changelog, notes, dependency lock, and generated parameter documentation reflect current chart behavior where those files are part of repository policy.
- [ ] Render and lint the chart with representative default, optional-feature, existing-resource, and diagnostic configurations; inspect rendered YAML for whitespace, selectors, API versions, secrets, probes, and rollouts.
