$version: "2"

namespace example.weather

// City 分組的 operation 都套用此 mixin。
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

/// 城市資料。
structure City {
    /// 城市代碼。
    @required
    id: CityId

    /// 城市名稱。
    @required
    name: String

    /// 地理座標。
    coordinates: Coordinates

    /// 建立時間。
    @jsonName("created_at")
    createdAt: DateTime
}

/// 建立城市時的請求資料。
structure NewCity {
    /// 城市代碼。
    @required
    id: CityId

    /// 城市名稱。
    @required
    name: String

    /// 地理座標。
    coordinates: Coordinates
}

list CityList {
    member: City
}

/// 取得單一城市。
@readonly
@http(method: "GET", uri: "/cities/{cityId}")
@examples([
    {
        title: "取得台北"
        input: { cityId: "tpe" }
        output: {
            city: {
                id: "tpe"
                name: "Taipei"
                coordinates: { latitude: 25.03, longitude: 121.56 }
            }
        }
    }
    {
        title: "找不到城市"
        input: { cityId: "zzz" }
        error: {
            shapeId: NotFound
            content: {
                code: "CITY_NOT_FOUND"
                message: "City 'zzz' does not exist."
            }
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

/// 列出城市。
@readonly
@http(method: "GET", uri: "/cities")
@examples([
    {
        title: "列出前兩筆城市"
        input: { limit: 2 }
        output: {
            items: [
                {
                    id: "tpe"
                    name: "Taipei"
                    coordinates: { latitude: 25.03, longitude: 121.56 }
                }
            ]
        }
    }
])
operation ListCities with [CityOperation, AuthenticatedOperation] {
    input := with [PaginatedInput] {}

    output := with [PaginatedOutput] {
        @required
        items: CityList
    }
}

/// 建立城市。
@http(method: "POST", uri: "/cities", code: 201)
operation CreateCity with [CityOperation, AdminOperation] {
    input := {
        @required
        @httpPayload
        city: NewCity
    }

    output := {
        @required
        @httpPayload
        city: City
    }
}

/// 刪除城市。
@idempotent
@http(method: "DELETE", uri: "/cities/{cityId}", code: 204)
operation DeleteCity with [CityOperation, AdminOperation] {
    input := {
        @required
        @httpLabel
        cityId: CityId
    }

    output := {}

    errors: [NotFound]
}
