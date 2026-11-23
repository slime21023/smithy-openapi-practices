# 附錄 A：Shapes 與 Traits 速查

| 定義 | 用途 | 注意 | 章 |
|---|---|---|---|
| `string`、`integer`、`long`、`timestamp`、`blob` | 基本型別 | 先包成具名 shape 再加限制；開啟 `useIntegerType` | [1](01-first-model.md)、[2](02-types-constraints.md) |
| `list`、`map`、`structure` | 集合與結構 | map 的 key 是 string | [2](02-types-constraints.md) |
| `enum`、`intEnum` | 固定值集合 | 消費端要能處理未知值 | [2](02-types-constraints.md) |
| `@required`、`@default` | 必填與預設 | 變更前先跑 Smithy Diff | [2](02-types-constraints.md)、[8](08-evolution-ci.md) |
| `@length`、`@range`、`@pattern` | 單一欄位限制 | 跨欄位規則由服務實作 | [2](02-types-constraints.md) |
| `union` | 互斥狀態 | 新增 variant 時消費端要能處理未知成員 | [3](03-domain-operations.md) |
| `@mixin` | 共用欄位 | 只共用語意相同的欄位 | [3](03-domain-operations.md) |
| `@input`、`@output` | 具名輸入／輸出結構 | 即使沒有欄位也建立 | [3](03-domain-operations.md) |
| `@error`、`@httpError` | 錯誤分類與狀態碼 | 每個 operation 用 `errors` 列出 | [3](03-domain-operations.md) |
| `resource` | CRUD 生命週期 | 不出現在 OpenAPI | [3](03-domain-operations.md) |
| `@restJson1`、`@http` | 協定與 method／路徑 | `@restJson1` 需 `use aws.protocols#restJson1` | [4](04-http-bindings.md) |
| `@httpLabel`、`@httpQuery`、`@httpHeader`、`@httpPayload` | 欄位的 HTTP 位置 | label 必須 required；payload 每結構最多一個 | [4](04-http-bindings.md) |
| `@readonly`、`@idempotent` | 操作語意 | 查詢標 `@readonly` | [4](04-http-bindings.md) |
| `@paginated` | 分頁欄位名稱 | 不出現在 OpenAPI；游標由服務實作 | [4](04-http-bindings.md) |
| `///`、`@title`、`@deprecated`、`@examples` | 文件與範例 | 範例須符合 shapes 與 errors | [5](05-docs-openapi.md) |
| `@httpBearerAuth`、`@httpApiKeyAuth`、`@auth` | 認證宣告；匿名端點用 `@auth([])` | 不驗證 token、不做授權 | [6](06-auth-audiences.md) |
| `@sensitive` | 敏感值 | 不加密、不從 response 移除 | [6](06-auth-audiences.md) |
| `@internal` + `excludeShapesByTrait` | 內部內容與公開投影 | 投影不是存取控制 | [6](06-auth-audiences.md) |
| `EmitEachSelector` | 自訂驗證規則 | 先用 `smithy select` 確認命中 | [7](07-validation.md) |

參考：[Smithy trait index](https://smithy.io/2.0/trait-index.html)

---

← [第 8 章：相容性與 CI](08-evolution-ci.md) · [目錄](README.md) · [附錄 B：Model Pull Request 審查清單](appendix-b-review.md) →
