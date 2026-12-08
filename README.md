# Smithy OpenAPI 文件設計模式

> 以 [Smithy IDL v2](https://smithy.io/2.0/) 作為 OpenAPI 文件的唯一事實來源（Single Source of Truth），透過 10 個通用設計模式建立可讀、可維護且可自動檢核的 API 模型。
>
> **適用環境**：Smithy IDL v2 · OpenAPI 3.1.0 · 已透過 Smithy CLI `1.75.0` 執行 `smithy build` 驗證（範例皆取自 Weather API）。

> [!NOTE]
> **適用範圍**：本文聚焦於 **API 文件產出**。不使用 `@paginated`、waiters、`@aws.api#service` 等 SDK 導向 trait；`resource` 僅作為分組與路徑骨架，不要求實作完整生命週期。

---

## 架構分層

本指南透過 Smithy 的語言機制消除重複與不一致，各層職責如下：

| 層次 | 負責內容 | 對應模式 |
| --- | --- | --- |
| `service` | 全域資訊、身分驗證、共用錯誤 | [P1](#p1-文件封面-service)、[P8](#p8-身分驗證宣告) |
| `resource` + operation mixin | 文件分組、路徑骨架、權限分級 | [P2](#p2-資源即分組resource--tag--路徑前綴)、[P9](#p9-權限分級-mixin) |
| 具名 `structure` | 對外公開的資料模型 | [P3](#p3-具名資源模型) |
| structure mixin | 跨端點共用欄位（分頁、錯誤 body） | [P4](#p4-橫切欄位-mixin)、[P5](#p5-錯誤即回應) |
| trait | 格式約束、範例、文件說明、狀態碼 | [P5](#p5-錯誤即回應)、[P6](#p6-可檢核的範例)、[P7](#p7-約束寫在型別上) |
| validator | 自動化團隊慣例檢核 | [P10](#p10-validator-守門) |

---

## 模式一覽

| # | 模式 | 核心原則 |
| --- | --- | --- |
| [P1](#p1-文件封面-service) | 文件封面 Service | `service` 只放全域資訊，業務細節下放至 resource 與 operation |
| [P2](#p2-資源即分組resource--tag--路徑前綴) | 資源即分組 | resource、tag、路徑前綴與資料夾四者對齊，tag 由 operation mixin 帶入 |
| [P3](#p3-具名資源模型) | 具名資源模型 | 回應 body 直接使用具名的資源 `structure` |
| [P4](#p4-橫切欄位-mixin) | 橫切欄位 Mixin | 分頁等跨端點欄位只定義一次，確保全站一致 |
| [P5](#p5-錯誤即回應) | 錯誤即回應 | 一種錯誤對應一個 `structure`，狀態碼由 `@httpError` 決定 |
| [P6](#p6-可檢核的範例) | 可檢核的範例 | `@examples` 隨建置自動檢核，避免文件範例過期 |
| [P7](#p7-約束寫在型別上) | 約束寫在型別上 | 以具名型別與 trait 表達格式、範圍與列舉，不寫在純文字描述中 |
| [P8](#p8-身分驗證宣告) | 身分驗證宣告 | 以 auth trait 宣告支援的方案，以 `@auth` 控制套用範圍 |
| [P9](#p9-權限分級-mixin) | 權限分級 Mixin | 以 mixin 統一管理公開、一般、管理三級權限與 401/403 錯誤 |
| [P10](#p10-validator-守門) | Validator 守門 | 將上述慣例寫成 validator，於 CI 階段自動擋下違規模型 |

---

## 專案結構與建置設定

### 目錄結構

一個 resource 對應一個資料夾與文件中的一個 tag 分組（完整可建置範例見 [`examples/weather-api`](examples/weather-api/)，建置方式見 [`examples/README.md`](examples/README.md)）：

```text
weather-api/
├── smithy-build.json
└── model/
    ├── main.smithy            # service：協定、身分驗證、全域錯誤（P1、P8）
    ├── validators.smithy      # 團隊慣例檢核規則（P10）
    ├── common/
    │   ├── auth.smithy        # 權限分級 operation mixin（P9）
    │   ├── errors.smithy      # ErrorBody mixin 與錯誤 structure（P5）
    │   ├── pagination.smithy  # 分頁 mixin（P4）
    │   └── types.smithy       # CityId、DateTime 等受約束型別（P7）
    ├── city/
    │   └── city.smithy        # CityResource、tag mixin、operations（P2、P3）
    ├── forecast/
    │   └── forecast.smithy    # 子資源 ForecastResource
    └── meta/
        └── health.smithy      # 不屬於任何 resource 的系統端點
```

### `smithy-build.json`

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
      "useIntegerType": true,
      "jsonAdd": {
        "/tags": [
          { "name": "City", "description": "城市資源：查詢、建立與刪除城市。" },
          { "name": "Forecast", "description": "天氣預報。" },
          { "name": "Meta", "description": "健康檢查等系統端點。" }
        ]
      }
    }
  }
}
```

關鍵設定說明如下：

| 設定 | 作用 |
| --- | --- |
| `tags: true` | 將 operation 上的 `@tags` 轉為 OpenAPI 文件分組 |
| `supportedTags` | 僅輸出白名單內的 tag，隱藏內部用途 tag |
| `useJsonName: true` | 以 `@jsonName` 決定對外輸出的 JSON 欄位名稱 |
| `useIntegerType: true` | 將 `Integer`／`Long` 在 OpenAPI 中標示為 `integer` |
| `jsonAdd` | 補上 Smithy 模型無法表達的欄位（如 tag 描述與排序） |

> [!TIP]
> 若 `service` 只套用單一協定，可省略 `protocol` 設定。

---

## 設計模式詳解

### P1. 文件封面 Service

**目的**：將 `service` 作為文件封面，集中定義 API 標題、說明、身分驗證與全域錯誤。

**做法**：
- 在 `service` 僅保留全域資訊（`@title`、`///` 說明、協定、身分驗證、全域錯誤），業務細節一律下放至 resource 與 operation。
- 僅在 `service.errors` 放入真正全域的錯誤（如 500）；401/403 改由 [P9](#p9-權限分級-mixin) 的權限 mixin 帶入，避免污染公開端點。

```smithy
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
```

---

### P2. 資源即分組（Resource = Tag = 路徑前綴）

**目的**：讓文件分組、URI 路徑與模型目錄一一對應，降低定位成本。

**做法**：
- 對齊四項命名：`CityResource` ↔ tag `City` ↔ `/cities` ↔ `model/city/`。
- 為每個 resource 定義一個帶 `@tags` 的 **operation mixin**，由該資源下的 operation 以 `with` 套用（標在 resource 上的 `@tags` 不會自動傳遞給 operation）。
- 以 `resources: [...]` 收納子資源，路徑延伸父資源（如 `/cities/{cityId}/forecast`）。
- 將不屬於任何 resource 的系統端點放在 `service.operations`，並給予固定 tag（如 `Meta`）。
- 透過 [P10](#p10-validator-守門) 確保每個 operation 都套用了 tag mixin。

```smithy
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

/// 取得單一城市。
@readonly
@http(method: "GET", uri: "/cities/{cityId}")
operation GetCity with [CityOperation] {
    input := {
        @required
        @httpLabel
        cityId: CityId
    }
    output := { ... }
}
```

---

### P3. 具名資源模型

**目的**：讓文件中的 Schema 以「資源本身」為主角，確保同一資源在所有端點共用同一個具名模型。

**做法**：
- 以具名 `structure` 表示資源資料（如 `City`），供所有相關 operation 共用。
- 回應 body 即為資源本身時，加上 `@httpPayload` 直接輸出該 `structure`。
- 回應包含「資料 + metadata」（如列表的 `items` + `nextToken`）時，使用一般 output 成員，不加 `@httpPayload`。
- **為 resource 加上 `Resource` 後綴**（如 `CityResource`）：同一 namespace 中 resource 與 structure 不可同名，因 resource 名稱不會出現在 OpenAPI 文件中，應將乾淨名稱留給資料模型。
- 統一命名規則：operation 採「動詞 + 資源」（`GetCity`、`ListCities`），資料模型採名詞（`City`、`NewCity`）。

```smithy
/// 城市資料。
structure City {
    @required
    id: CityId

    @required
    name: String

    coordinates: Coordinates
}

/// 取得單一城市。
@readonly
@http(method: "GET", uri: "/cities/{cityId}")
operation GetCity with [CityOperation] {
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
}
```

---

### P4. 橫切欄位 Mixin

**目的**：將跨端點重複出現的欄位（如分頁參數、錯誤 body）集中定義，確保全站命名與約束一致。

**做法**：
- 以 **structure mixin** 定義共用欄位，在 `input :=`／`output :=` 中使用 `with [...]` 套用。
- 在 mixin 本身使用 `//` 一般註解，僅在成員上使用 `///` 文件註解。

> [!IMPORTANT]
> 標在 mixin 本身的 `///` 會被套用該 mixin 的 shape 繼承並成為其文件說明，因此 mixin 說明一律使用 `//`。

```smithy
// 列表類 operation 的分頁輸入。
@mixin
structure PaginatedInput {
    /// 上一頁回傳的 nextToken。
    @httpQuery("nextToken")
    nextToken: String

    /// 每頁筆數。
    @httpQuery("limit")
    @range(min: 1, max: 100)
    limit: Integer
}

// 列表類 operation 的分頁輸出。
@mixin
structure PaginatedOutput {
    /// 下一頁的 token；沒有下一頁時省略。
    nextToken: String
}

/// 列出城市。
@readonly
@http(method: "GET", uri: "/cities")
operation ListCities with [CityOperation] {
    input := with [PaginatedInput] {}

    output := with [PaginatedOutput] {
        @required
        items: CityList
    }
}
```

---

### P5. 錯誤即回應

**目的**：讓每個端點可能回傳的錯誤，在文件中具備一致的結構與明確的 HTTP 狀態碼。

**做法**：
- 為每種錯誤定義獨立的 `structure`，搭配 `@error` 標示類別、`@httpError` 標示狀態碼。
- 以 `ErrorBody` mixin 統一所有錯誤的回應格式。
- 依作用範圍歸位：全域錯誤放 `service`，端點專屬錯誤放 `operation.errors`，401/403 交由 [P9](#p9-權限分級-mixin) 管理。
- 同一 operation 中，一個 HTTP 狀態碼只對應一種錯誤；更細的業務分類透過 `code` 欄位區分。

```smithy
// 所有錯誤回應共用的 body。
@mixin
structure ErrorBody {
    /// 機器可讀的錯誤代碼。
    @required
    code: String

    /// 給人看的錯誤訊息。
    @required
    message: String
}

/// 找不到指定的資源。
@error("client")
@httpError(404)
structure NotFound with [ErrorBody] {}

/// 伺服器內部錯誤。
@error("server")
@httpError(500)
structure InternalError with [ErrorBody] {}

operation GetCity with [CityOperation] {
    // ...
    errors: [NotFound]
}
```

---

### P6. 可檢核的範例

**目的**：將範例寫在模型中並於建置時自動檢核，確保文件範例永不過期。

**做法**：
- 在主要 operation 上以 `@examples` 撰寫至少一個成功範例。
- 透過 `smithy build` 自動檢核範例是否符合 input/output 的型別與約束（不符合即建置失敗）。
- 撰寫錯誤情境範例時，使用 `error: { shapeId: ..., content: {...} }` 格式。

```smithy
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
])
operation GetCity with [CityOperation] { ... }
```

---

### P7. 約束寫在型別上

**目的**：以可機讀的 trait 表達格式、範圍與列舉，取代容易遺漏的純文字描述，並確保相同概念共用同一型別。

**做法**：
- 建立具名的受約束型別（如 `CityId`、`DateTime`）供全專案共用。
- 優先使用 `@pattern`、`@length`、`@range`、`enum`、`@deprecated` 與 `@sensitive` 表達約束。
- 時間欄位一律使用帶 `@timestampFormat("date-time")` 的具名型別（`DateTime`），不直接使用原始 `Timestamp`。
- 模型內部維持 `camelCase`；若對外 JSON 命名不同，加上 `@jsonName`（需在 `smithy-build.json` 開啟 `useJsonName`）。

```smithy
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

structure City {
    // ...

    /// 建立時間。
    @jsonName("created_at")
    createdAt: DateTime
}
```

---

### P8. 身分驗證宣告

**目的**：在文件中明確呈現 API 支援的身分驗證方案，以及各端點所需的驗證方式。

**做法**：
- 在 `service` 上套用 auth trait 宣告支援的方案：`@httpBearerAuth`、`@httpApiKeyAuth`、`@httpBasicAuth`、`@httpDigestAuth`、`@aws.auth#sigv4`。
- 以 `@auth([...])` 設定預設套用的方案與優先順序（列出多個表示任一通過即可）。
- 在個別 operation 上以 `@auth([...])` 覆寫；公開端點明確標示 `@auth([])`。未覆寫者沿用 `service` 設定。
- 若使用 OAuth2，模型中先以 `@httpBearerAuth` 表示，再於 `smithy-build.json` 的 `jsonAdd` 補上 flows 與 scopes。

```smithy
@restJson1
@httpBearerAuth
@httpApiKeyAuth(name: "X-Api-Key", in: "header")
@auth([httpBearerAuth, httpApiKeyAuth])
service Weather { ... }
```

---

### P9. 權限分級 Mixin

**目的**：讓每個端點的權限等級一目了然，並確保 401/403 僅出現在需要身分驗證的端點。

**做法**：
- 比照 [P2](#p2-資源即分組resource--tag--路徑前綴)，以 **operation mixin** 封裝 `@auth` 與對應錯誤。
- 定義三級權限：`PublicOperation`、`AuthenticatedOperation`、`AdminOperation`，每個 operation 擇一套用。
- 透過多重 mixin 組合（`with [CityOperation, AdminOperation]`）同時表達「所屬分組」與「權限等級」；mixin 的 `errors` 會自動與 operation 本身的 `errors` 合併。

```smithy
@error("client") @httpError(401) structure Unauthorized with [ErrorBody] {}
@error("client") @httpError(403) structure Forbidden with [ErrorBody] {}

// 公開端點：不需身分驗證。
@mixin
@auth([])
operation PublicOperation {}

// 一般端點：接受 Bearer 或 API Key，自動帶入 401/403。
@mixin
operation AuthenticatedOperation {
    errors: [Unauthorized, Forbidden]
}

// 管理端點：僅接受 Bearer token。
@mixin
@auth([httpBearerAuth])
operation AdminOperation {
    errors: [Unauthorized, Forbidden]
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
```

---

### P10. Validator 守門

**目的**：將團隊慣例轉為可執行規則，在 CI 階段自動擋下違規模型。

**做法**：
- 在模型中定義 `metadata validators`，以 `EmitEachSelector` 搭配 selector 找出違規 shape。
- `EmitEachSelector` 預設嚴重度為 `DANGER`；**`smithy build` 遇到 `DANGER` 或 `ERROR` 即建置失敗**，直接接入 CI 即可生效。
- 針對 operation 的 selector 一律加上 `:not([trait|mixin])`，避免誤判 operation mixin。
- 至少涵蓋五項基本規則：operation 必備 `@tags`、`///` 說明、`@http`；錯誤必備 `@httpError`；寫入類 operation 不可為公開端點。

<details>
<summary>展開完整 <code>validators.smithy</code> 範例</summary>

```smithy
$version: "2"

metadata validators = [
    {
        name: "EmitEachSelector"
        id: "OperationMissingTags"
        message: "每個 operation 都要有 @tags（請套用該 resource 的 operation mixin）"
        configuration: {
            selector: "operation:not([trait|mixin]):not([trait|tags])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "OperationMissingDocs"
        message: "每個 operation 都要有文件說明"
        configuration: {
            selector: "operation:not([trait|mixin]):not([trait|documentation])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "OperationMissingHttp"
        message: "每個 operation 都要有 @http"
        configuration: {
            selector: "operation:not([trait|mixin]):not([trait|http])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "ErrorMissingHttpError"
        message: "每個錯誤都要有 @httpError"
        configuration: {
            selector: "structure[trait|error]:not([trait|httpError])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "WriteOperationMustBeAuthed"
        message: "寫入類 operation 不可設為公開端點"
        severity: "DANGER"
        configuration: {
            selector: "operation:not([trait|mixin]):not([trait|readonly])[trait|auth|(length) = 0]"
        }
    }
]
```

</details>

> [!TIP]
> 撰寫或除錯 selector 時，可先執行 `smithy select --selector '<selector>'` 確認實際比對到的 shape。

---

## PR 檢查清單

<details>
<summary>展開完整檢查清單（適合貼入 PR Template）</summary>

**專案與設定**
- [ ] 一個 resource 一個資料夾，`common/` 放共用型別、錯誤、mixin
- [ ] `smithy-build.json` 已啟用 `tags: true`、`supportedTags`、`useJsonName`、`useIntegerType`
- [ ] `jsonAdd` 已補上頂層 `tags` 的描述與排序
- [ ] CI 已設定執行 `smithy build`，文件完全由模型產生

**Service 與 Resource**
- [ ] `service` 有 `@title` 與 `///` 說明
- [ ] `service.errors` 只放全域錯誤（如 500）
- [ ] resource 名稱帶 `Resource` 後綴，與 tag、URI 前綴對齊
- [ ] 每個 resource 皆有帶 `@tags` 的 operation mixin
- [ ] 非 resource 端點有固定 tag（如 `Meta`）

**Operation**
- [ ] 具備 `@http`、`///` 說明、tag mixin、權限 mixin
- [ ] 讀取類標 `@readonly`，刪除與 PUT 類標 `@idempotent`
- [ ] 回應即資源本身時使用 `@httpPayload`
- [ ] 列表端點套用 `PaginatedInput`／`PaginatedOutput`
- [ ] 主要 operation 具備 `@examples`
- [ ] 命名符合「動詞 + 資源」

**Shape**
- [ ] 資料模型為具名 `structure`，名稱即對外 Schema 名稱
- [ ] ID、日期、列舉等皆為具名受約束型別
- [ ] `timestamp` 皆有 `@timestampFormat`
- [ ] mixin 本身的註解使用 `//`（非 `///`）

**錯誤與安全**
- [ ] 每種錯誤獨立 `structure`，具備 `@error`、`@httpError` 並共用 `ErrorBody`
- [ ] 同一 operation 中一個狀態碼只對應一種錯誤
- [ ] 401/403 由權限 mixin 帶入，不出現於公開端點
- [ ] 公開端點明確標示 `@auth([])`
- [ ] OAuth2 需求已透過 `jsonAdd` 補上

**守門**
- [ ] validators 涵蓋：tags、documentation、http、httpError、寫入端點不可公開
- [ ] 所有 operation selector 皆排除 mixin（`:not([trait|mixin])`）

</details>

---

## 延伸主題

- [Agent Skill（`skills/smithy-openapi`）](skills/smithy-openapi/SKILL.md)：可直接安裝給 AI Agent 使用的 Smithy OpenAPI 設計模式 Skill
- [範例與驗證指令](examples/README.md)：完整 `weather-api` 專案與 P10 反例測試
- [受眾投影（Public / Internal）](docs/projections.md)：用 `@internal` 與 `projections` 產出公開與內部兩份 OpenAPI
- [模型演進與 CI 治理](docs/evolution-ci.md)：結合 `smithy validate`、`smithy build` 與 `smithy diff` 守住相容性

---

## 參考資料

- [Smithy 2.0 規格](https://smithy.io/2.0/spec/index.html) · [Mixins](https://smithy.io/2.0/spec/mixins.html) · [HTTP 綁定 trait](https://smithy.io/2.0/spec/http-bindings.html)
- [身分驗證 trait（auth）](https://smithy.io/2.0/spec/authentication-traits.html) · [Selectors](https://smithy.io/2.0/spec/selectors.html) · [Model validation（EmitEachSelector）](https://smithy.io/2.0/spec/model-validation.html)
- [Smithy → OpenAPI 轉換](https://smithy.io/2.0/guides/model-translations/converting-to-openapi.html) · [aws.protocols#restJson1](https://smithy.io/2.0/aws/protocols/aws-restjson1-protocol.html)