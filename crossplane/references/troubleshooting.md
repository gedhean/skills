# Troubleshooting

## Diagnostic Order

1. Identify the failing resource: XRD, XR, Composition, Function, Provider,
   ProviderConfig, or managed resource.
2. Inspect its conditions and Kubernetes events before changing configuration.
3. Verify the deployed Crossplane and provider versions.
4. Check schema and composition compatibility using the matching local CRDs.
5. Separate manifest errors from environment failures such as credentials, IAM,
   quota limits, service availability, or an existing external resource.

## Common Failures

| Symptom | Checks |
| --- | --- |
| XRD is not established | XRD conditions, schema validity, served versions |
| XR creates no resources | Composition selection, `compositeTypeRef`, function health, pipeline events |
| Pipeline fails | Function reference, installed package, input `apiVersion` and `kind` |
| Managed resource fails validation | Exact provider CRD/version and `forProvider` fields |
| Managed resource cannot reconcile | ProviderConfig, credentials, IAM, region, quotas, external state |
| XR never becomes ready | Composed-resource conditions and readiness strategy |
| Field is rejected or ignored | Confirm the field in the exact downloaded or official provider CRD |

## Evidence Rules

- Quote relevant condition reasons and event messages.
- Do not call provider/IAM/quota failures Crossplane schema failures.
- Do not change provider versions as a first response to a reconciliation error.
- Record version assumptions and distinguish local schema evidence from online
  documentation when reporting a diagnosis.
