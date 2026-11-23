# AWS Smithy Contract-First 實戰指南

以 Smithy 定義 REST API、產出優質 OpenAPI 的繁體中文教材。全書以同一個 **Product 目錄服務**貫穿，只收錄實務常用、不易誤用的寫法。讀者應熟悉 TypeScript、Node.js 和 REST。

## 學習路線

| 里程碑 | 章節 | 能力驗收 |
|---|---|---|
| M1 模型基礎 | 1–2 | 建置第一個模型，用型別與限制描述資料。 |
| M2 語意建模 | 3 | 建模領域狀態、操作、資源與錯誤。 |
| M3 HTTP 與文件 | 4–5 | 綁定 HTTP，產出附文件與範例的 OpenAPI。 |
| M4 安全與受眾 | 6 | 宣告認證，產出公開與內部兩份 OpenAPI。 |
| M5 治理與演進 | 7–8 | 以驗證規則、Smithy Diff 和 CI 守住模型品質。 |

## 章節

- [前言：先建模型，再談實作](docs/smithy-guide/00-preface.md)
- [第 1 章：第一個模型到 OpenAPI](docs/smithy-guide/01-first-model.md)
- [第 2 章：型別與限制](docs/smithy-guide/02-types-constraints.md)
- [第 3 章：領域模型、操作與錯誤](docs/smithy-guide/03-domain-operations.md)
- [第 4 章：HTTP 綁定](docs/smithy-guide/04-http-bindings.md)
- [第 5 章：文件與 OpenAPI 產出](docs/smithy-guide/05-docs-openapi.md)
- [第 6 章：認證與受眾投影](docs/smithy-guide/06-auth-audiences.md)
- [第 7 章：模型驗證規則](docs/smithy-guide/07-validation.md)
- [第 8 章：相容性與 CI](docs/smithy-guide/08-evolution-ci.md)

附錄：[Shapes 與 Traits 速查](docs/smithy-guide/appendix-a-traits.md) · [PR 審查清單](docs/smithy-guide/appendix-b-review.md)

## 範例與版本

各章的獨立範例、版本和建置方式見[範例說明](examples/README.md)。

參考：[Smithy 2.0 Specification](https://smithy.io/2.0/spec/index.html) · [Smithy CLI](https://smithy.io/2.0/guides/smithy-cli/index.html)
