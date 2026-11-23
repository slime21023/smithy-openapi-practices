# 第 7 章：模型驗證規則

> [!IMPORTANT]
> **本章結論**：把團隊慣例寫成 validators 放進模型，`smithy validate` 就會自動擋下不符規範的定義；逐 shape 的規則用 `EmitEachSelector` 和 selector 就能完成。

範例：[`examples/ch07-validation`](../../examples/ch07-validation/)。

## 7.1 在 metadata 中宣告 validators

Validators 寫在模型的 `metadata validators` 裡。內建的 linter 需要 `smithy-linters` 依賴：

```json
"maven": {
  "dependencies": ["software.amazon.smithy:smithy-linters:1.75.0"]
}
```

範例用 `StandardOperationVerb` 限定 operation 名稱的動詞：

```smithy
metadata validators = [
    {
        name: "StandardOperationVerb"
        configuration: {
            verbs: ["Create", "Delete", "Get", "List", "Update"]
        }
    }
]
```

## 7.2 用 selector 寫自己的規則

Selector 依 shape 類型、trait 和關係選出 shapes。`EmitEachSelector` 對每個命中的 shape 發出一個事件，未抑制的事件會讓 `smithy validate` 失敗。

```smithy
{
    name: "EmitEachSelector"
    id: "MissingOperationDocumentation"
    configuration: {
        messageTemplate: "Operation `@{id}` needs documentation."
        selector: "operation :not([trait|documentation])"
    }
}
{
    name: "EmitEachSelector"
    id: "ListOperationWithoutPagination"
    configuration: {
        messageTemplate: "List operation `@{id}` must use @@paginated."
        selector: "operation[id|name^=List] :not([trait|paginated])"
    }
}
```

| 規則 | 擋下什麼 |
|---|---|
| `MissingOperationDocumentation` | 沒有 `///` 文件的 operation |
| `ListOperationWithoutPagination` | 名稱以 `List` 開頭但沒有 `@paginated` 的 operation |

寫好 selector 後，先用 `smithy select` 確認它命中預期的 shapes，再放進 validator：

```sh
smithy select --selector "operation :not([trait|documentation])"
```

## 7.3 以反例確認規則有效

`invalid/` 目錄放了兩個故意違規的 operation：

```sh
cd examples/ch07-validation/invalid
smithy validate
```

輸出應包含 `MissingOperationDocumentation` 與 `ListOperationWithoutPagination`。

需要暫時豁免某條規則時，suppression 必須寫明理由並經過審查。

## 驗收

- `examples/ch07-validation` 的正常模型通過 `smithy validate`。
- `invalid/` 觸發兩條預期的規則。
- 用 `smithy select` 列出兩個 selector 的命中 shapes。

參考：[Model linters](https://smithy.io/2.0/guides/model-linters.html)、[Selectors](https://smithy.io/2.0/spec/selectors.html)

---

← [第 6 章：認證與受眾投影](06-auth-audiences.md) · [目錄](README.md) · [第 8 章：相容性與 CI](08-evolution-ci.md) →
