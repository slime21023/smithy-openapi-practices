$version: "2"

namespace example.weather

// Forecast 分組的 operation 都套用此 mixin。
@mixin
@tags(["Forecast"])
operation ForecastOperation {}

resource ForecastResource {
    identifiers: { cityId: CityId }
    read: GetForecast
}

/// 天氣預報資料。
structure Forecast {
    /// 城市代碼。
    @required
    cityId: CityId

    /// 溫度數值。
    @required
    temperature: Double

    /// 溫度單位。
    @required
    unit: TemperatureUnit

    /// 預報更新時間。
    @required
    @jsonName("updated_at")
    updatedAt: DateTime
}

/// 取得指定城市的天氣預報。
@readonly
@http(method: "GET", uri: "/cities/{cityId}/forecast")
@examples([
    {
        title: "取得台北攝氏預報"
        input: { cityId: "tpe", unit: "celsius" }
        output: {
            forecast: {
                cityId: "tpe"
                temperature: 26.5
                unit: "celsius"
                updatedAt: "2026-12-01T08:00:00Z"
            }
        }
    }
])
operation GetForecast with [ForecastOperation, AuthenticatedOperation] {
    input := {
        @required
        @httpLabel
        cityId: CityId

        /// 顯示的溫度單位（預設攝氏）。
        @httpQuery("unit")
        unit: TemperatureUnit
    }

    output := {
        @required
        @httpPayload
        forecast: Forecast
    }

    errors: [NotFound]
}
