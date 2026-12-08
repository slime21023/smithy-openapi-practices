# 受眾投影（Public / Internal OpenAPI）

當同一份 API 模型同時服務外部開發者與內部系統時，可用 `@internal` 標記內部限定內容，再透過 `smithy-build.json` 的 `projections` 產出**公開**與**內部**兩份 OpenAPI 文件，無需維護兩套模型。

> [!NOTE]
> Projection 只控制**文件可見範圍**，不是存取控制。服務端對內部路徑仍須執行身分驗證與權限檢查。

## 1. 在模型中標記 `@internal`

`@internal` 可標在 operation 或 structure 成員上：

```smithy
namespace example.weather

/// 取得城市內部稽核資訊。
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

    /// 內部資料來源註記（僅內部文件可見）。
    @internal
    sourceNotes: String
}
```

## 2. 在 `smithy-build.json` 設定 `projections`

`public` projection 移除所有帶 `@internal` 的 shape 與成員，並清除因此失去引用的殘留 shape；`internal` projection 則保留完整模型：

```json
{
  "version": "1.0",
  "sources": ["model"],
  "plugins": {
    "openapi": {
      "service": "example.weather#Weather",
      "protocol": "aws.protocols#restJson1",
      "version": "3.1.0",
      "tags": true,
      "supportedTags": ["City", "Forecast", "Meta"],
      "useJsonName": true,
      "useIntegerType": true
    }
  },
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

## 3. 產物位置

執行 `smithy build` 後，各 projection 會分別產出獨立的 OpenAPI 文件：

| Projection | 產物路徑 | 內容 |
| --- | --- | --- |
| `public` | `build/smithy/public/openapi/Weather.openapi.json` | 不含 `GetCityAudit` 與 `sourceNotes` |
| `internal` | `build/smithy/internal/openapi/Weather.openapi.json` | 完整包含所有公開與內部定義 |

---

回到 [README](../README.md) · [模型演進與 CI](evolution-ci.md)
