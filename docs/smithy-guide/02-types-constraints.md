# 第 2 章：型別與限制

> [!IMPORTANT]
> **本章結論**：先定義具名 shape，再把限制寫在 shape 上；enum 要讓消費端能處理未知值；`@required` 和 `@default` 描述契約，不是資料庫行為。

## 2.1 用具名 shape 包裝 primitive

把限制寫在具名 shape 上，所有引用處就會一致，模型也讀得出欄位的領域意義。

```smithy
@length(min: 1, max: 64)
@pattern("^[A-Z][A-Za-z0-9-]*$")
string ProductName

@range(min: 1, max: 1000)
integer PageSize
```

常用 primitive：`String`、`Boolean`、`Integer`、`Long`、`Double`、`Timestamp`、`Blob`。

## 2.2 集合：list、map、structure

| 型別 | 用途 |
|---|---|
| `list` | 同型別、有順序的集合 |
| `map` | key 為 string 的對照表 |
| `structure` | 不同型別成員的組合 |

`@length` 放在集合上限制項目數，放在 member 上限制每個值：

```smithy
@length(max: 20)
list Tags {
    @length(min: 1, max: 32)
    member: String
}
```

## 2.3 enum 要讓消費端能處理未知值

```smithy
enum ProductState {
    ACTIVE
    ARCHIVED
}
```

服務日後可以新增 enum 成員，所以消費端程式要能保存並處理沒見過的值。整數枚舉用 `intEnum`，寫法相同，成員改寫成 `LOW = 1`。

## 2.4 必填與預設值

Structure 成員預設 optional，加上 `@required` 才是必填。`@default` 告訴消費端缺值時代表什麼。

```smithy
structure Product {
    @required
    productId: ProductId

    @required
    name: ProductName

    @default("ACTIVE")
    state: ProductState
}
```

> [!WARNING]
> **相容性影響**：新增或移除 `@required`、`@default` 會改變既有消費端看到的契約，修改前先用[第 8 章](08-evolution-ci.md)的 Smithy Diff 檢查。

## 2.5 限制只涵蓋單一欄位

`@length`、`@range`、`@pattern` 只能描述「看值本身就能判斷」的規則。跨欄位或需要查資料庫的規則，由服務實作。

## 2.6 對應到 OpenAPI

| Smithy | OpenAPI schema |
|---|---|
| `@length`（字串） | `minLength`／`maxLength` |
| `@length`（集合） | `minItems`／`maxItems` |
| `@range` | `minimum`／`maximum` |
| `@pattern` | `pattern` |
| `@required` | 所屬物件的 `required` 陣列 |
| `@default` | `default` |
| `enum` | 字串的 `enum` |
| `integer`、`intEnum` | `integer`（需開啟 `useIntegerType`，見[第 1 章](01-first-model.md)） |
| `map` | `object` 加 `additionalProperties` |

## 驗收

- 為字串、數值和 list 各選一個有理由的限制。
- 說明為什麼新增 enum 值時，消費端必須能處理未知值。
- 執行 `examples/ch02-types-constraints` 的 `smithy validate`。

參考：[Simple types](https://smithy.io/2.0/spec/simple-types.html)、[Constraint traits](https://smithy.io/2.0/spec/constraint-traits.html)

---

← [第 1 章：第一個模型到 OpenAPI](01-first-model.md) · [目錄](README.md) · [第 3 章：領域模型、操作與錯誤](03-domain-operations.md) →
