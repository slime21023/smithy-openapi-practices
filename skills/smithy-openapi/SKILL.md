---
name: smithy-openapi
description: >-
  Design, author, review, and validate Smithy IDL v2 models as the single source
  of truth for OpenAPI 3.1.0 documentation using 10 opinionated patterns (P1-P10).
  Use when creating a new Smithy API project, adding or refactoring Smithy
  resources, operations, shapes, errors, auth mixins, or validators for OpenAPI
  output, or configuring public/internal projections and Smithy Diff CI checks.
  Do not use for AWS SDK code generation, @paginated/waiters workflows, or
  hand-editing raw OpenAPI YAML/JSON without Smithy.
---

# Smithy OpenAPI Documentation Patterns

Build readable, maintainable, and automatically validated **OpenAPI 3.1.0** specs from **Smithy IDL v2** (baseline: Smithy CLI `1.75.0`).

## Scope & Hard Rules

This skill targets **API documentation generation**, not SDK codegen:

- **NEVER** use SDK-oriented traits: `@paginated`, waiters, or `@aws.api#service`.
- **NEVER** put `///` doc comments on a `@mixin` shape itself (they leak onto every shape that applies the mixin). Always use `//` on the mixin and `///` only on its members.
- **ALWAYS** suffix resources with `Resource` (e.g., `CityResource`) so the clean noun (`City`) stays available for the public `structure` schema.
- **ALWAYS** exclude mixins in operation validators with `:not([trait|mixin])`.
- **ALWAYS** map at most one error `structure` per HTTP status code on any single operation (use an error `code` field for finer distinctions).
- **ALWAYS** treat `resource` as a grouping and URI skeleton only; do not force full lifecycle operations if the API does not need them.

---

## Core Patterns (P1–P10)

Read [references/patterns.md](./references/patterns.md) when you need exact IDL snippets for any pattern below.

| Pattern | Rule |
| --- | --- |
| **P1. Service as Cover** | Keep `service` limited to `@title`, `///` description, protocol (`@restJson1`), auth traits, and truly global errors (e.g., `500`). Never put `401`/`403` on `service.errors`. |
| **P2. Resource = Group** | Align 4 names: `<Name>Resource` ↔ tag `<Name>` ↔ URI prefix `/<plural>` ↔ `model/<name>/`. Carry `@tags` via an operation mixin (`<Name>Operation`) because `@tags` on a `resource` does not propagate to operations. Put non-resource endpoints in `service.operations` with a fixed tag (e.g., `Meta`). |
| **P3. Named Resource Models** | Reuse a named `structure` (`City`) across operations. Use `@httpPayload` when the body is the resource itself; omit `@httpPayload` when returning data + metadata (e.g., `items` + `nextToken`). Name operations `VerbResource` (`GetCity`) and models as nouns (`City`, `NewCity`). |
| **P4. Cross-Cutting Mixins** | Define shared fields (pagination, error body) once as structure mixins (`PaginatedInput`, `PaginatedOutput`, `ErrorBody`) and apply with `input := with [...]` / `output := with [...]`. |
| **P5. Errors as Responses** | One error `structure` per HTTP status with `@error("client"|"server")`, `@httpError(code)`, and `with [ErrorBody]`. Scope errors by layer: global (`service`), auth (`AuthenticatedOperation`/`AdminOperation`), endpoint-specific (`operation.errors`). |
| **P6. Validated Examples** | Add `@examples` on primary operations (including error cases via `error: { shapeId: ..., content: {...} }`) so `smithy build` rejects stale examples. |
| **P7. Constraints on Types** | Express formats and bounds via named constrained types (`@pattern`, `@length`, `@range`, `enum`, `@deprecated`, `@sensitive`) rather than prose. Always wrap `timestamp` in a named type with `@timestampFormat("date-time")`. Keep model fields `camelCase` and use `@jsonName` with `useJsonName: true` when wire JSON differs. |
| **P8. Auth Declarations** | Declare supported schemes on `service` (`@httpBearerAuth`, `@httpApiKeyAuth`, etc.) and default policy via `@auth([...])`. Override per operation; mark public endpoints explicitly with `@auth([])`. For OAuth2, model with `@httpBearerAuth` and patch flows/scopes via `jsonAdd`. |
| **P9. Permission Mixins** | Define three operation mixins — `PublicOperation` (`@auth([])`), `AuthenticatedOperation` (`errors: [Unauthorized, Forbidden]`), and `AdminOperation` (`@auth([httpBearerAuth])` + `401`/`403`). Compose with tag mixins: `operation DeleteCity with [CityOperation, AdminOperation]`. |
| **P10. Validator Gate** | Enforce team conventions in `model/validators.smithy` using `EmitEachSelector` (default severity `DANGER` fails `smithy build` in CI). |

---

## Workflows

### 1. Initialize a New Smithy OpenAPI Project

1. Create the standard directory layout:
   ```text
   <service-api>/
   ├── smithy-build.json
   └── model/
       ├── main.smithy           # service (P1, P8)
       ├── validators.smithy     # P10 rules
       ├── common/
       │   ├── auth.smithy       # Public/Authenticated/Admin mixins (P9)
       │   ├── errors.smithy     # ErrorBody + error structures (P5)
       │   ├── pagination.smithy # PaginatedInput/Output mixins (P4)
       │   └── types.smithy      # Constrained scalar/enum/shared types (P7)
       ├── <resource>/
       │   └── <resource>.smithy # Resource, tag mixin, models, operations (P2, P3, P6)
       └── meta/
           └── health.smithy     # Non-resource system endpoints
   ```
2. Copy and adapt [resources/smithy-build.json](./resources/smithy-build.json) (update `service`, `supportedTags`, and `jsonAdd./tags`).
3. Copy [resources/validators.smithy](./resources/validators.smithy) into `model/validators.smithy`.
4. Author `common/`, `main.smithy`, and resource files following P1–P9 (see [references/patterns.md](./references/patterns.md)).
5. Run the **Verification Loop** below.

### 2. Add or Modify a Resource or Operation

1. Ensure the 4-way alignment (P2): `<Name>Resource`, `<Name>Operation` (`@tags(["<Name>"])`), URI prefix, and `model/<name>/`. Also add the tag to `supportedTags` and `jsonAdd./tags` in `smithy-build.json` if new.
2. Compose both a **tag mixin** and a **permission mixin** on every operation: `with [<Name>Operation, <Permission>Operation]`.
3. Mark read operations `@readonly` and PUT/DELETE operations `@idempotent`.
4. Use `@httpPayload` on single-resource bodies; use `PaginatedInput`/`PaginatedOutput` on list operations.
5. Add or update `@examples` on primary operations and reuse constrained types from `common/types.smithy`.
6. Run the **Verification Loop** below.

### 3. Review or Refactor an Existing Smithy Model

Check the model against these common violations before approving:

- `service.errors` contains `401`/`403` instead of delegating to permission mixins.
- `resource` lacks `Resource` suffix or omits a matching `@tags` operation mixin.
- Any `@mixin` uses `///` instead of `//`.
- `@paginated` is used instead of `PaginatedInput`/`PaginatedOutput`.
- Raw `Timestamp` is used without `@timestampFormat`.
- Write operations (without `@readonly`) use `@auth([])` or `PublicOperation`.
- Validator selectors on `operation` omit `:not([trait|mixin])`.
- `smithy-build.json` is missing `tags: true`, `supportedTags`, `useJsonName: true`, or `useIntegerType: true`.

### 4. Advanced Governance (Load On Demand)

- **Public vs. Internal OpenAPI outputs**: Read [references/projections.md](./references/projections.md).
- **Breaking-change detection & CI (`smithy diff`)**: Read [references/evolution-ci.md](./references/evolution-ci.md).

---

## Verification Loop (Mandatory)

After any model or config change, run inside the project directory:

```sh
smithy validate
smithy build
```

- Both commands must exit `0` with zero `DANGER` or `ERROR` findings.
- Confirm the generated OpenAPI 3.1.0 artifact exists under `build/smithy/source/openapi/`.
- When authoring or debugging validator selectors, test them first with:
  ```sh
  smithy select --selector '<selector>'
  ```
