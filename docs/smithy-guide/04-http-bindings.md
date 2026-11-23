# 第 4 章：HTTP 綁定

> [!IMPORTANT]
> **本章結論**：`@http` 決定 method 與路徑，`@restJson1` 決定序列化方式，binding traits 決定每個欄位出現在 HTTP 的哪個位置；沒有綁定的欄位進入 JSON body。

範例：[`examples/ch04-http-bindings`](../../examples/ch04-http-bindings/)。

## 4.1 Protocol 與 `@http` 各管一層

```smithy
use aws.protocols#restJson1

@restJson1
service ProductService {
    version: "2026-01-01"
    operations: [GetProduct, ListProducts, CreateProduct, UploadProductData]
}

@readonly
@http(method: "GET", uri: "/products/{productId}")
operation GetProduct {
    input: GetProductInput
    output: GetProductOutput
    errors: [ProductNotFound]
}
```

- `@restJson1` 放在 service 上，定義 JSON 序列化規則；需要 `smithy-aws-traits` 依賴。
- `@http` 放在 operation 上，指定 method、URI 和成功狀態碼（`code`，預設 200）。
- 查詢操作標 `@readonly`；可安全重送的寫入操作（如 PUT、DELETE）標 `@idempotent`。

## 4.2 Binding traits 決定欄位位置

```smithy
@input
structure GetProductInput {
    @required
    @httpLabel
    productId: ProductId

    @httpQuery("includeHistory")
    includeHistory: Boolean
}

@output
structure GetProductOutput {
    @required
    product: ProductSummary

    @httpHeader("ETag")
    etag: String
}
```

| Trait | 位置 | 規則 |
|---|---|---|
| `@httpLabel` | URI 路徑 | 必須 `@required`，名稱與 URI 的 `{label}` 相同 |
| `@httpQuery("name")` | query string | — |
| `@httpHeader("Name")` | header | — |
| `@httpPayload` | 整個 body | 每個結構最多一個；用於 `Blob` 上傳或單一結構 body |
| （不加） | JSON body | — |

GET 和 DELETE 的 input 只用 label、query、header，不放 body。

上傳檔案時用 `@httpPayload` 綁一個 `Blob`，搭配 `Content-Type` header：

```smithy
@input
structure UploadProductDataInput {
    @required
    @httpLabel
    productId: ProductId

    @httpHeader("Content-Type")
    contentType: String

    @required
    @httpPayload
    content: Blob
}
```

## 4.3 分頁

```smithy
@readonly
@paginated(inputToken: "nextToken", outputToken: "nextToken", pageSize: "pageSize", items: "items")
@http(method: "GET", uri: "/products")
operation ListProducts { … }
```

`@paginated` 宣告分頁欄位的名稱，Smithy 會檢查這些成員確實存在。分頁參數本身要用 `@httpQuery` 綁定，OpenAPI 只會看到一般的 query parameter；`@paginated` 不會出現在產物中。

> [!NOTE]
> **邊界**：游標與穩定排序由服務實作。

## 驗收

- 在 OpenAPI 產物中確認 `productId` 是 path parameter、`includeHistory` 是 query parameter、`ETag` 是 response header。
- 把 `@httpLabel` 成員改名，確認 `smithy validate` 失敗。
- 執行 `examples/ch04-http-bindings` 的 `smithy validate` 與 `smithy build`。

參考：[HTTP bindings](https://smithy.io/2.0/spec/http-bindings.html)、[Behavior traits](https://smithy.io/2.0/spec/behavior-traits.html)

---

← [第 3 章：領域模型、操作與錯誤](03-domain-operations.md) · [目錄](README.md) · [第 5 章：文件與 OpenAPI 產出](05-docs-openapi.md) →
