$version: "2"

namespace example.weather

/// 城市代碼，三個小寫英文字母（例如 `tpe`）。
@pattern("^[a-z]{3}$")
@length(min: 3, max: 3)
string CityId

/// ISO 8601 日期時間（RFC 3339）。
@timestampFormat("date-time")
timestamp DateTime

/// 溫度單位。
enum TemperatureUnit {
    CELSIUS = "celsius"
    FAHRENHEIT = "fahrenheit"
}

/// 地理座標。
structure Coordinates {
    /// 緯度。
    @required
    @range(min: -90, max: 90)
    latitude: Double

    /// 經度。
    @required
    @range(min: -180, max: 180)
    longitude: Double
}
