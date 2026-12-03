# XRD, XR, and Composition Guidance

## Requirements Intake

Before designing an XRD, establish:

- The platform outcome and the intended API consumers.
- Whether the API creates managed resources, performs a read-only lookup, or
  integrates with an external service.
- Consumer-configurable inputs, defaults, and validation constraints.
- Observed outputs that consumers or operators need in `status`.
- The Crossplane, provider, and function versions involved.
- Connection details, external lookups, references/selectors, and lifecycle
  expectations such as deletion, import, and updates.

Ask concise questions when these decisions cannot be recovered from the target
repository. Do not add provider implementation fields to the XR contract just
to avoid making a design decision.

## Pattern Selection

| Pattern | Characteristics | Design approach |
| --- | --- | --- |
| Managed-resource API | Creates cloud or Kubernetes resources | Compose version-verified provider managed resources. |
| Data-source API | Reads external data without managing infrastructure | Model a status-oriented contract and avoid creating managed resources. |
| External-service integration | Synchronizes with an HTTP or SaaS API | Use a custom function only when an existing provider or function cannot model the integration safely. |

## Design Order

1. Define the platform consumer outcome and lifecycle expectations.
2. Define a small XR contract with stable inputs in `spec`.
3. Define observed outputs in `status`.
4. Create the XRD schema, including required fields, defaults, enums, and
   validation where they are product constraints.
5. Create a Composition with a matching `compositeTypeRef`.
6. Add composed resources through an appropriate function pipeline.
7. Define readiness and connection-detail behavior.

## XRD Checklist

- The XRD `group`, `names.plural`, `names.kind`, and served version form the
  intended XR API.
- XRD schema fields make a clear distinction between required consumer input,
  optional input, and observed status.
- The XR consumer contract does not expose provider-specific fields unless they
  are intentionally part of the platform API.
- Defaults, enums, patterns, and ranges represent durable API constraints.
- API evolution avoids silently removing or renaming established fields.
- Status exposes stable, non-secret observations that consumers or operators
  need, such as an endpoint, external identifier, or synchronization state.
- Add `additionalPrinterColumns` when they answer common operator questions,
  such as a primary input, readiness/synchronization state, or endpoint.

## API Evolution

Treat an XRD as a long-lived Kubernetes CRD API. Served versions are
round-trippable views of the same stored resource, not independent APIs.

- Prefer backward-compatible additions over introducing a new XR version.
- Add required fields sparingly. Prefer optional fields with safe defaults when
  the platform can determine a value.
- Prefer string enums over boolean fields when a policy may grow beyond two
  states.
- Prefer arrays when a field may need to support multiple values later.
- Reserve room for predictable variants with a discriminator and optional,
  variant-specific objects.
- Do not remove an old required field or add a required field that existing
  objects cannot satisfy without planning cross-version compatibility.
- Review representative XR manifests with platform API consumers before
  establishing the schema.

## XR Checklist

- `apiVersion` and `kind` match an XRD-served version and kind.
- Required `spec` values satisfy the XRD schema.
- Composition selection is explicit or follows the intended default/selector
  policy.
- The XR does not contain provider implementation details that belong in the
  Composition.

## Composition Checklist

- `spec.compositeTypeRef.apiVersion` and `kind` exactly match the XR.
- Function-based compositions set `spec.mode: Pipeline`.
- Pipeline steps have stable names and reference installed functions.
- Each function input uses its documented `apiVersion` and `kind`.
- Composed resource names are stable across reconciliations.
- References/selectors connect dependent composed resources where appropriate.
- Readiness, connection details, deletion behavior, and ownership are explicit.

## Review Boundaries

An XRD defines the custom API. An XR is an instance of that API. A Composition
translates the XR into composed resources. A managed resource represents an
actual provider object. Review each boundary separately before changing YAML.

## Completion Checklist

- XRD naming, served versions, and OpenAPI schema are valid.
- The consumer contract, defaults, and API-evolution constraints were reviewed.
- XR and `compositeTypeRef` API versions and kinds match exactly.
- Provider CRDs and examples were checked at the selected provider version.
- ProviderConfig, selectors/references, readiness, connection details, and
  deletion behavior are deliberate.
- Useful printer columns are present where they improve operator visibility.
- Consumer-facing usage examples are added or updated when the XR API changes.
- Prerequisite, permission, and troubleshooting documentation is updated when
  behavior is non-obvious or the API uses custom integration logic.
- Rendered manifests are validated with available schema or cluster tooling.
