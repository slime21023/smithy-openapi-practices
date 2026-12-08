# Audience Projections (Public vs. Internal OpenAPI)

Generate separate **public** and **internal** OpenAPI 3.1.0 documents from a single Smithy model using `@internal` and `projections`.

> Projections control **documentation visibility only**, not runtime access control. Always enforce auth and authorization in the service layer.

## 1. Mark Internal Shapes or Members

```smithy
/// Internal audit endpoint.
@internal
@readonly
@http(method: "GET", uri: "/internal/cities/{cityId}/audit")
operation GetCityAudit with [CityOperation, AdminOperation] {
    input := {
        @required
        @httpLabel
        cityId: CityId
    }
    output := {
        @required
        lastSyncedAt: DateTime
    }
}

structure City {
    @required
    id: CityId

    @required
    name: String

    /// Internal-only metadata field.
    @internal
    sourceNotes: String
}
```

## 2. Configure Projections in `smithy-build.json`

```json
{
  "projections": {
    "public": {
      "transforms": [
        { "name": "excludeShapesByTrait", "args": { "traits": ["internal"] } },
        { "name": "removeUnusedShapes" }
      ]
    },
    "internal": {
      "transforms": []
    }
  }
}
```

## 3. Outputs

After running `smithy build`:

- `build/smithy/public/openapi/<Service>.openapi.json` — excludes `@internal` operations, members, and orphaned shapes.
- `build/smithy/internal/openapi/<Service>.openapi.json` — includes the complete model.
