# Composition Functions

## Function Selection

| Need | Typical choice |
| --- | --- |
| Small, static resource set | Function Patch and Transform |
| Declarative resources with expression-based wiring | YAML/CEL-capable function |
| Templates, loops, and conditionals | Function Go Templating |
| Dynamic logic in Python | Function Python or Function Pythonic |
| KCL configuration | Function KCL |
| Custom rendering/reconciliation behavior | Custom Go or Python function |

Select a function based on the desired authoring model and team conventions,
not on familiarity alone. Verify the selected function's current package and
input contract from local or official function documentation.

## Pipeline Rules

- Set `spec.mode: Pipeline`.
- Reference an installed `Function` by its metadata name.
- Use the function-specific input `apiVersion` and `kind`.
- Keep composed resource names stable.
- Treat the function output as desired composed resources; Crossplane handles
  their lifecycle, including deletion.
- Add a readiness strategy deliberately, for example an appropriate readiness
  function where the design needs aggregate XR readiness.
- Preserve prior desired state when the selected function contract requires it.

## Validation

Before authoring a pipeline step, verify the Function package version, its
input schema, and compatible Crossplane version. Do not copy an input object
from a different composition function just because it has similar semantics.

## Custom Function Safety

Use a custom function only when the desired behavior cannot be modeled with an
available provider or composition function.

- Make external operations idempotent: identify existing state before creating
  or changing it.
- Set readiness according to the platform contract and observed state. Do not
  report ready solely to suppress reconciliation.
- Surface actionable errors and conditions. Do not silently discard exceptions
  or retain stale status after a failed operation.
- Grant the function only the Kubernetes RBAC and external permissions it needs.
- Use explicit secret references and TLS verification. Do not embed credentials,
  bypass certificate verification, or expose secrets through XR status.
- Rate-limit external polling only when required by the remote API or platform
  behavior, and preserve status intentionally when a poll is skipped.
