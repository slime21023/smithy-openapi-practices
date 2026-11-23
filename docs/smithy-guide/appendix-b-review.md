# 附錄 B：Model Pull Request 審查清單

## 資料與操作

- [ ] 欄位使用具名 shape，並有合理的限制。（[第 2 章](02-types-constraints.md)）
- [ ] 消費端能處理 enum 與 union 的未知值；互斥狀態用 union 表達。（第 [2](02-types-constraints.md)、[3](03-domain-operations.md) 章）
- [ ] 每個 operation 有具名的 `@input`／`@output`，並以 `errors` 列出錯誤。（[第 3 章](03-domain-operations.md)）
- [ ] Resource 的生命週期操作與 identifier 一致。（[第 3 章](03-domain-operations.md)）

## HTTP 與文件

- [ ] HTTP method、URI 和 binding traits 符合規則；GET／DELETE 不帶 body。（[第 4 章](04-http-bindings.md)）
- [ ] 分頁有對應的服務實作與測試。（[第 4 章](04-http-bindings.md)）
- [ ] Operation 都有文件；棄用項目寫明替代方案；`@examples` 涵蓋成功與錯誤。（[第 5 章](05-docs-openapi.md)）
- [ ] OpenAPI 產物已依[第 5 章](05-docs-openapi.md)清單核對。（[第 5 章](05-docs-openapi.md)）

## 安全與受眾

- [ ] 認證宣告符合預期；匿名操作標 `@auth([])`。（[第 6 章](06-auth-audiences.md)）
- [ ] 授權在服務中實作；`@sensitive` 值不會出現在 log。（[第 6 章](06-auth-audiences.md)）
- [ ] Public 產物不含 `@internal` 內容。（[第 6 章](06-auth-audiences.md)）

## 治理與相容性

- [ ] `smithy validate` 與 `smithy build` 成功；suppression 有核准理由。（[第 7 章](07-validation.md)）
- [ ] Smithy Diff 與 baseline 比較；破壞性變更已有版本策略。（[第 8 章](08-evolution-ci.md)）
- [ ] OpenAPI 產物由本次提交重新建置，而非手動修改。（[第 8 章](08-evolution-ci.md)）

---

← [附錄 A：Shapes 與 Traits 速查](appendix-a-traits.md) · [目錄](README.md)
