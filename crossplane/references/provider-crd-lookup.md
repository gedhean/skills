# Provider CRD Lookup

## Required Lookup Sequence

1. Identify the provider family, provider version, and package.
2. Locate the package under:

   ```text
   references/crossplane-docs/providers/<family>/<version>/<package>/
   ```

3. Locate the exact CRD in `crds/` using the resource's `metadata.name` or its
   API group and plural-name filename pattern.
4. Read the CRD to confirm:
   - `spec.group`
   - `spec.names.kind` and `spec.names.plural`
   - Served API versions and their OpenAPI schemas
   - `spec.forProvider`
   - `spec.initProvider`, if available
   - `spec.providerConfigRef`
   - `status.atProvider` and conditions
5. Read the closest example from `examples/` in the same package.
6. Author only fields supported by that CRD version.

## AWS Package Layout

For `provider-family-aws` version `v2.8.0`, package material is under:

```text
references/crossplane-docs/providers/provider-family-aws/v2.8.0/
  provider-aws-<service>/
    crds/
    examples/
```

Examples are scoped to the provider service directory by the downloader. For
example, `provider-aws-rds/examples/` contains RDS examples and
`provider-aws-s3/examples/` contains S3 examples.

## Provider Safety Rules

- Do not replace `aws.m.upbound.io` with `aws.upbound.io`, or vice versa,
  without confirming the intended CRD and scope.
- Do not assume an example supports all CRD fields or represents a production
  configuration.
- Do not fabricate `forProvider`, `initProvider`, selector, or reference fields.
- Prefer selectors/references over hardcoded identifiers when a composition
  creates the dependency.
- Confirm the `ProviderConfig` API and credentials model from the installed
  family/provider package documentation.
