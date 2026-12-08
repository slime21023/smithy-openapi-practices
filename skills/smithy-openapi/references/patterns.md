# Smithy OpenAPI Pattern Snippets (P1–P9)

Reference IDL snippets aligned with [SKILL.md](../SKILL.md). For P10 validators, use [resources/validators.smithy](../resources/validators.smithy).

## P1 & P8 — Service Cover & Auth

```smithy
$version: "2"

namespace example.weather

use aws.protocols#restJson1

/// Weather query API providing cities and forecasts.
@title("Weather API")
@restJson1
@httpBearerAuth
@httpApiKeyAuth(name: "X-Api-Key", in: "header")
@auth([httpBearerAuth, httpApiKeyAuth])
service Weather {
    version: "2026-12-01"
    resources: [CityResource]
    operations: [GetHealth]
    errors: [InternalError]
}
```

## P2, P3 & P6 — Resource Group, Named Model, Examples

```smithy
$version: "2"

namespace example.weather

// All City operations apply this mixin.
@mixin
@tags(["City"])
operation CityOperation {}

resource CityResource {
    identifiers: { cityId: CityId }
    read: GetCity
    list: ListCities
    create: CreateCity
    delete: DeleteCity
    resources: [ForecastResource]
}

/// City record.
structure City {
    @required
    id: CityId

    @required
    name: String

    @jsonName("created_at")
    createdAt: DateTime
}

/// Get a single city.
@readonly
@http(method: "GET", uri: "/cities/{cityId}")
@examples([
    {
        title: "Get Taipei"
        input: { cityId: "tpe" }
        output: {
            city: { id: "tpe", name: "Taipei" }
        }
    }
    {
        title: "City not found"
        input: { cityId: "zzz" }
        error: {
            shapeId: NotFound
            content: { code: "CITY_NOT_FOUND", message: "City not found." }
        }
    }
])
operation GetCity with [CityOperation, AuthenticatedOperation] {
    input := {
        @required
        @httpLabel
        cityId: CityId
    }
    output := {
        @required
        @httpPayload
        city: City
    }
    errors: [NotFound]
}
```

## P4 — Cross-Cutting Mixins (Pagination)

```smithy
// Pagination input for list operations.
@mixin
structure PaginatedInput {
    /// Cursor from the previous page.
    @httpQuery("nextToken")
    nextToken: String

    /// Page size.
    @httpQuery("limit")
    @range(min: 1, max: 100)
    limit: Integer
}

// Pagination output for list operations.
@mixin
structure PaginatedOutput {
    /// Cursor for the next page; omitted on the last page.
    nextToken: String
}

/// List cities.
@readonly
@http(method: "GET", uri: "/cities")
operation ListCities with [CityOperation, AuthenticatedOperation] {
    input := with [PaginatedInput] {}
    output := with [PaginatedOutput] {
        @required
        items: CityList
    }
}
```

## P5 — Errors as Responses

```smithy
// Shared error response body.
@mixin
structure ErrorBody {
    /// Machine-readable error code.
    @required
    code: String

    /// Human-readable error message.
    @required
    message: String
}

/// Resource not found.
@error("client")
@httpError(404)
structure NotFound with [ErrorBody] {}

/// Internal server error.
@error("server")
@httpError(500)
structure InternalError with [ErrorBody] {}
```

## P7 — Constraints on Types

```smithy
/// Three-letter lowercase city code (e.g., `tpe`).
@pattern("^[a-z]{3}$")
@length(min: 3, max: 3)
string CityId

/// ISO 8601 timestamp (RFC 3339).
@timestampFormat("date-time")
timestamp DateTime

/// Temperature unit.
enum TemperatureUnit {
    CELSIUS = "celsius"
    FAHRENHEIT = "fahrenheit"
}
```

## P9 — Permission-Tier Operation Mixins

```smithy
@error("client") @httpError(401) structure Unauthorized with [ErrorBody] {}
@error("client") @httpError(403) structure Forbidden with [ErrorBody] {}

// Public endpoint: no authentication required.
@mixin
@auth([])
operation PublicOperation {}

// Standard authenticated endpoint: inherits service @auth, adds 401/403.
@mixin
operation AuthenticatedOperation {
    errors: [Unauthorized, Forbidden]
}

// Admin endpoint: requires Bearer token only, adds 401/403.
@mixin
@auth([httpBearerAuth])
operation AdminOperation {
    errors: [Unauthorized, Forbidden]
}
```
