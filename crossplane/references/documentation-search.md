# Documentation Search

## Select Versions

Crossplane core and providers have independent versions. Determine both before
giving version-specific advice.

1. Inspect project manifests, Helm values, package references, and lock files.
2. If they do not specify versions, inspect locally downloaded documentation.
3. If multiple local versions could apply, ask the user which version is
   deployed unless the project establishes a clear default.
4. Do not use `latest` for a version-specific answer without saying so.

## Local Documentation

| Need | Path |
| --- | --- |
| Core Crossplane documentation | `references/crossplane-docs/<crossplane-version>/` |
| Core CRD schemas | `references/crossplane-docs/<crossplane-version>/api/crds/` |
| Composition manifests | `references/crossplane-docs/<crossplane-version>/manifests/` |
| Provider CRDs/examples | `references/crossplane-docs/providers/<family>/<provider-version>/<package>/` |
| Function docs/examples | `references/crossplane-docs/functions/<function-name>/<function-version>/` |
| Function SDK docs/API sources | `references/crossplane-docs/function-sdks/<sdk-name>/<sdk-version>/` |

Useful core entry points include:

- `composition/composite-resource-definitions.md`
- `composition/composite-resources.md`
- `composition/compositions.md`
- `guides/function-patch-and-transform.md`
- `packages/functions.md`
- `managed-resources/managed-resources.md`
- `guides/troubleshoot-crossplane.md`

Search by kind, API group, plural resource name, field name, or function name.
Read the actual CRD when validating an API field; guide prose and examples are
supporting context, not substitutes for the schema.

## Official Online Fallback

Use online sources only after checking local docs, or when the needed version,
provider package, CRD, or function is not downloaded locally.

Use sources in this order:

1. Version-matched Crossplane documentation at `https://docs.crossplane.io/`.
2. Upbound Marketplace's versioned provider page. For example:
   `https://marketplace.upbound.io/providers/upbound/provider-family-aws/v2.8.0`
3. The provider source repository at the matching tag for generated CRDs and
   examples.
4. The function's official package or repository documentation for function
   input contracts.

Keep the selected version in each URL. In a response, identify facts that came
from online documentation and do not present them as locally validated.

## Search Examples

For an Upjet AWS S3 Bucket at provider version `v2.8.0`, inspect:

```text
references/crossplane-docs/providers/provider-family-aws/v2.8.0/
  provider-aws-s3/crds/s3.aws.m.upbound.io_buckets.yaml
  provider-aws-s3/examples/namespaced/v1beta1/bucket.yaml
```

For an RDS resource, begin with the downloaded `provider-aws-rds` package,
then choose the exact CRD and example matching the requested API group and kind.

For function-go-templating version `v0.12.5`, inspect:

```text
references/crossplane-docs/functions/function-go-templating/v0.12.5/
  README.md
  example/
```

For a custom TypeScript function using SDK version `v0.7.0`, inspect:

```text
references/crossplane-docs/function-sdks/function-sdk-typescript/v0.7.0/
  USAGE.md
  src/request/request.ts
  src/response/response.ts
```
