---
name: crossplane
description: >-
  Use this skill when designing, authoring, reviewing, or troubleshooting
  Crossplane XRDs, XRs, Compositions, composition functions, Providers,
  ProviderConfigs, managed resources, or Upjet provider CRDs and examples.
  Use it for platform APIs that compose cloud resources, even when the request
  only names an AWS resource such as an RDS instance or S3 bucket. Do not use
  it for generic Kubernetes manifests that do not use Crossplane.
compatibility: Requires local repository access. Internet access is optional for official Crossplane and provider documentation fallback.
metadata:
  author: Flutter Brazil
  version: "1.0"
---

# Crossplane

Use this skill to produce version-correct Crossplane guidance and manifests.
Treat Crossplane and provider versions as separate compatibility boundaries.
Never infer a provider field, function input, API version, or resource kind
from memory when the matching schema can be read.

## Workflow

1. Identify the requested artifact: XRD, XR, Composition, Function, Provider,
   ProviderConfig, managed resource, connection details, or reconciliation issue.
2. Determine the Crossplane and provider versions from the repository manifests.
   If they are absent, inspect the downloaded documentation directories. Ask a
   short question if more than one compatible version exists and the choice is
   material.
3. Search local documentation first. Read the matching core schema, provider
   CRD, and provider example before writing or reviewing a manifest.
4. Use official online documentation only when the requested version, package,
   CRD, or function documentation is absent locally. Keep online lookups pinned
   to the selected version.
5. State the Crossplane version, provider version, and material assumptions in
   the response. Clearly label any information verified online rather than from
   the repository.

Read [documentation search](references/documentation-search.md) for paths,
version selection, and official online fallback rules.

## Authoring Rules

- Start an XRD from the platform consumer contract, not the provider's full
  schema. Expose stable desired inputs in `spec` and observed outputs in
  `status`.
- Ensure an XR's `apiVersion` and `kind` are served by its XRD. Ensure a
  Composition's `spec.compositeTypeRef` matches the XR exactly.
- Use `spec.mode: Pipeline` for composition function pipelines. Verify each
  function's package, input `apiVersion`, and input `kind` from documentation.
- For a managed resource, confirm its exact `apiVersion`, `kind`, fields under
  `spec.forProvider`, initialization behavior, ProviderConfig reference, and
  status fields against its downloaded provider CRD.
- Prefer references and selectors when composing dependent resources instead of
  hardcoding provider identifiers that Crossplane should wire together.
- Define readiness and connection-detail behavior intentionally. Do not assume
  every managed resource publishes connection details.
- Preserve existing conventions in the target repository and validate rendered
  YAML against available schemas or cluster tooling.

Read [XRD, XR, and Composition guidance](references/xrd-xr-composition.md)
before designing or reviewing a platform API. Read [composition functions](references/composition-functions.md)
when selecting or configuring a function.

## Provider Resources

When using a provider package, first locate its exact version and package, then
read its CRD and an example from that package. Provider API groups that look
similar can have different scopes and schemas; do not substitute them.

Read [provider CRD lookup](references/provider-crd-lookup.md) for the required
lookup sequence and the AWS provider directory layout.

## Troubleshooting

For a failing Crossplane resource, inspect the resource conditions and events
before changing manifests. Separate schema/configuration errors from external
environment failures such as provider credentials, IAM permissions, quotas, or
resource name conflicts.

Read [troubleshooting](references/troubleshooting.md) for the diagnostic order.
