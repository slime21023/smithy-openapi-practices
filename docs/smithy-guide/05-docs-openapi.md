# 第 5 章：文件與 OpenAPI 產出

> [!IMPORTANT]
> **本章結論**：文件和範例直接寫在模型裡，OpenAPI 產物就自帶說明；Resource 結構和自訂 trait 不會轉出，建置後要用檢查清單核對產物。

範例：[`examples/ch05-docs-openapi`](../../examples/ch05-docs-openapi/)。

## 5.1 文件寫在模型裡

| 寫法 | 用途 |
|---|---|
| `///` | shape 或 member 的說明（CommonMark），轉成 OpenAPI 的 `description` |
| `@title` | 人類可讀的名稱，放在 service 上即為 API 標題 |
| `@deprecated(message: "...", since: "...")` | 棄用標記，`message` 寫明替代方案 |

```smithy
@title("Product API")
@restJson1
service ProductService {
    version: "2026-01-01"
    operations: [GetProduct]
}

/// Return a product by its identifier.
@readonly
@http(method: "GET", uri: "/products/{productId}")
operation GetProduct { … }
```

## 5.2 用 `@examples` 提供成功與錯誤範例

`@examples` 套用在 operation 上。範例較長時，用 `apply` 放在定義之外，保持 operation 本體簡潔：

```smithy
apply GetProduct @examples([
    {
        title: "Read a product"
        input: { productId: "p-123" }
        output: { product: { productId: "p-123", name: "Keyboard" } }
    }
    {
        title: "Product does not exist"
        input: { productId: "missing" }
        error: {
            shapeId: ProductNotFound
            content: { message: "Product not found" }
        }
    }
])
```

範例資料必須符合 shapes 與限制；錯誤範例的 `shapeId` 必須是該 operation 的 `errors` 之一。違反時 `smithy validate` 會失敗。

## 5.3 OpenAPI 產物要逐項核對

本書範例固定輸出 OpenAPI 3.0.2。Smithy 模型中下列內容不會出現在 OpenAPI：

- Resource 結構（[第 3 章](03-domain-operations.md)）。
- 自訂 trait。

建置後依此清單檢查 `build/smithy/source/openapi/` 的產物：

- `paths` 與 HTTP methods 符合模型。
- parameters、request body、schemas 和 responses 完整。
- 每個 `errors` 都有對應的 response。
- security schemes 與 operation security 符合認證設定（[第 6 章](06-auth-audiences.md)）。
- `@examples` 的成功與錯誤範例都已產出。

## 驗收

- 建置範例，在產物中找到 API 標題、`GetProduct` 的 description 和兩個範例。
- 把錯誤範例的 `shapeId` 改成未宣告的錯誤，確認 `smithy validate` 失敗。
- 依 5.3 清單檢查一次產物。

參考：[Documentation traits](https://smithy.io/2.0/spec/documentation-traits.html)、[Converting to OpenAPI](https://smithy.io/2.0/guides/converting-to-openapi.html)

---

← [第 4 章：HTTP 綁定](04-http-bindings.md) · [目錄](README.md) · [第 6 章：認證與受眾投影](06-auth-audiences.md) →
