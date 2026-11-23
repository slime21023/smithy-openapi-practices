# 第 3 章：領域模型、操作與錯誤

> [!IMPORTANT]
> **本章結論**：互斥狀態用 `union`；共用欄位用 mixin；每個 operation 都用具名的 `@input`／`@output` 結構並列出錯誤；有識別子和 CRUD 生命週期的實體才建模成 resource。

範例：[`examples/ch03-domain-operations`](../../examples/ch03-domain-operations/)。

## 3.1 互斥狀態用 union

一個商品只會採用一種計價方式。用兩個 optional 欄位表達，無法阻止呼叫端兩個都填；用 `union`，每個值只能帶一種 variant。

```smithy
union PricingPlan {
    flat: FlatPrice
    perUnit: PerUnitPrice
}

structure FlatPrice {
    @required
    price: PriceCents
}

structure PerUnitPrice {
    @required
    unitPrice: PriceCents

    @required
    minimumUnits: Integer
}

@range(min: 0)
integer PriceCents
```

金額用整數的最小貨幣單位（分）表示，避免浮點誤差。

> [!WARNING]
> **相容性影響**：新增 variant 時，消費端要能處理未知成員；移除或改名 variant 會破壞相容性。

## 3.2 共用欄位用 mixin

多個結構有語意相同的欄位時，用 `@mixin` 定義一次，再以 `with` 引入：

```smithy
@mixin
structure AuditFields {
    createdAt: Timestamp
    updatedAt: Timestamp
}

@output
structure GetProductOutput with [AuditFields] {
    @required
    productId: ProductId

    @required
    name: ProductName

    @required
    pricing: PricingPlan
}
```

範例中 `GetProductOutput` 和 `UpdateProductOutput` 都引入 `AuditFields`。

## 3.3 Operation 用具名的 input 與 output

```smithy
@readonly
operation GetProduct {
    input: GetProductInput
    output: GetProductOutput
    errors: [ProductNotFound, ProductServiceUnavailable]
}

@input
structure GetProductInput {
    @required
    productId: ProductId
}
```

即使目前沒有欄位，也建立具名結構（例如 `ListProductsInput {}`），日後才有地方加欄位與文件。

## 3.4 錯誤分成 client 與 server

錯誤是加上 `@error` 的 structure，`@httpError` 指定 HTTP 狀態碼：

```smithy
@error("client")
@httpError(404)
structure ProductNotFound {
    message: String
}

@error("server")
@httpError(503)
structure ProductServiceUnavailable {
    message: String
}
```

每個 operation 用 `errors` 列出可能的錯誤，OpenAPI 會據此產生對應的 response。

## 3.5 有生命週期的實體用 resource

Resource 把同一個實體的 CRUD 操作綁在一起，Smithy 會檢查每個操作的識別子是否一致：

```smithy
resource Product {
    identifiers: { productId: ProductId }
    create: CreateProduct
    read: GetProduct
    update: UpdateProduct
    delete: DeleteProduct
    list: ListProducts
}
```

| 生命週期 | 輸入要求 | 必要 trait |
|---|---|---|
| `create` | 不含 `productId`（由服務產生） | — |
| `read` | 含 `@required productId` | `@readonly` |
| `update` | 含 `@required productId` | — |
| `delete` | 含 `@required productId` | `@idempotent` |
| `list` | 不含 `productId` | `@readonly` |

Input 成員名稱與 identifier 相同（`productId`）時，Smithy 自動對應。

> [!NOTE]
> **邊界**：Resource 結構不會出現在 OpenAPI；它的價值是讓 Smithy 在建置時檢查 CRUD 操作的一致性。

## 驗收

- 將「email／webhook／queue 只能選一個」建模為 union。
- 漏掉 `GetProductInput` 的 `@required` 時，確認 `smithy validate` 失敗；補回後成功。
- 執行 `examples/ch03-domain-operations` 的 `smithy validate`。

參考：[Aggregate types](https://smithy.io/2.0/spec/aggregate-types.html)、[Service types](https://smithy.io/2.0/spec/service-types.html)

---

← [第 2 章：型別與限制](02-types-constraints.md) · [目錄](README.md) · [第 4 章：HTTP 綁定](04-http-bindings.md) →
