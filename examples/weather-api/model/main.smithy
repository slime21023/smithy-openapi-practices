$version: "2"

namespace example.weather

use aws.protocols#restJson1

/// 天氣查詢 API，提供城市與天氣預報資料。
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
