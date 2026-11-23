# 第 6 章：認證與受眾投影

> [!IMPORTANT]
> **本章結論**：在 service 上宣告認證方式，OpenAPI 就會帶出 security scheme；用 `@internal` 標記內部內容，再以 projection 產出公開與內部兩份 OpenAPI。兩者都不會在執行期驗證身份或權限。

範例：[`examples/ch06-auth-audiences`](../../examples/ch06-auth-audiences/)。

## 6.1 認證方式宣告在 service 上

```smithy
@restJson1
@httpBearerAuth
@auth([httpBearerAuth])
service ProductService {
    version: "2026-01-01"
    operations: [GetProductDetail, GetProductAudit, HealthCheck]
}

@auth([])
@readonly
@http(method: "GET", uri: "/health")
operation HealthCheck {}
```

| 設定 | 位置 | 意義 | OpenAPI |
|---|---|---|---|
| `@httpBearerAuth` | service | 支援 `Authorization: Bearer` | `securitySchemes` 中的 http bearer |
| `@httpApiKeyAuth(name: "X-Api-Key", in: "header")` | service | 支援 API key | `securitySchemes` 中的 apiKey |
| `@auth([httpBearerAuth])` | service | 所有 operation 預設使用 bearer | 頂層 `security` |
| `@auth([])` | operation | 不需認證，匿名呼叫 | 該 operation 的 `security: []` |

匿名端點用 `@auth([])`。`@optionalAuth`（可帶可不帶認證）不會反映在 OpenAPI，產物會把該端點顯示成需要 bearer，所以本書不使用。

> [!NOTE]
> **邊界**：認證宣告只描述呼叫方式。驗證 token、判斷使用者能否執行某操作（授權），都在服務的 middleware 實作。

需要保護的值（例如密鑰）在 shape 上加 `@sensitive`，表示實作不得把它寫進錯誤訊息與 log；它不會加密資料，也不會從 response 中移除。

## 6.2 用 `@internal` 標記內部內容

`@internal` 可以標在 operation 或 member 上：

```smithy
@internal
@readonly
@http(method: "GET", uri: "/internal/products/{productId}/audit")
operation GetProductAudit {
    input: GetProductAuditInput
    output: GetProductAuditOutput
}

structure ProductDetail {
    @required
    productId: ProductId

    @required
    name: String

    @internal
    costNotes: String
}
```

## 6.3 用 projection 產出兩份 OpenAPI

```mermaid
flowchart LR
    M["model/main.smithy"] --> P1["public projection<br/>excludeShapesByTrait + removeUnusedShapes"]
    M --> P2["internal projection<br/>不做轉換"]
    P1 --> O1["public OpenAPI<br/>不含 GetProductAudit、costNotes"]
    P2 --> O2["internal OpenAPI<br/>含全部內容"]
```

`smithy-build.json` 的 `projections` 從同一份模型產生不同版本。Public 版移除 `@internal` 內容，再清掉因此失去引用的 shapes：

```json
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
```

建置後，每個 projection 各有一份產物：

| Projection | 產物位置 | 內容 |
|---|---|---|
| `public` | `build/smithy/public/openapi/` | 不含 `GetProductAudit` 與 `costNotes` |
| `internal` | `build/smithy/internal/openapi/` | 含全部 |

> [!NOTE]
> **邊界**：Projection 只控制文件內容。服務端對 `/internal/...` 路徑仍要做認證與授權。

## 驗收

- 在產物中找到 bearer security scheme，並確認 `/health` 的 `security` 為空陣列。
- 比較兩份產物，確認 public 版沒有 audit 路徑和 `costNotes`。
- 新增一個 `@internal` member，確認它只出現在 internal 版。

參考：[Authentication traits](https://smithy.io/2.0/spec/authentication-traits.html)、[Build config: projections](https://smithy.io/2.0/guides/building-models/build-config.html)

---

← [第 5 章：文件與 OpenAPI 產出](05-docs-openapi.md) · [目錄](README.md) · [第 7 章：模型驗證規則](07-validation.md) →
