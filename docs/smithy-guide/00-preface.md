# 前言：先建模型，再談實作

> [!IMPORTANT]
> **本書結論**：用 Smithy 把 REST API 契約寫成一份模型，再從模型產生 OpenAPI。本書只教能產出好 OpenAPI 的寫法，冷門或容易用錯的語法不收錄。

適合熟悉 TypeScript、Node.js 和 REST 的讀者。

## Smithy 把契約集中在一份模型

Code-First 團隊常在 Controller、DTO、驗證器和 OpenAPI 文件之間重複描述同一份契約，最後彼此不一致。Smithy 用 shapes 定義資料與操作，用 traits 附加限制與語意，再由工具驗證模型並產生 OpenAPI。

## 全書用同一個 Product 案例

各章範例都是同一個 Product 目錄服務：namespace `example.products`、service `ProductService`。[第 1 章](01-first-model.md)只有一個 `GetProduct`，之後每章加入型別、領域狀態、HTTP 綁定、文件、認證、投影和治理規則。

## 學習路線

| 里程碑 | 章節 | 完成後能做到 |
|---|---|---|
| M1 模型基礎 | 1–2 | 建置第一個模型，用型別與限制描述資料。 |
| M2 語意建模 | 3 | 建模領域狀態、操作、資源與錯誤。 |
| M3 HTTP 與文件 | 4–5 | 綁定 HTTP，產出附文件與範例的 OpenAPI。 |
| M4 安全與受眾 | 6 | 宣告認證方式，產出公開與內部兩份 OpenAPI。 |
| M5 治理與演進 | 7–8 | 以驗證規則和 Smithy Diff 守住模型品質。 |

每章的 `examples/chXX-*` 都是獨立專案，版本與批次驗證方式見[範例說明](../../examples/README.md)。

參考：[Smithy 2.0 Specification](https://smithy.io/2.0/spec/index.html)

---

[目錄](README.md) · [第 1 章：第一個模型到 OpenAPI](01-first-model.md) →
