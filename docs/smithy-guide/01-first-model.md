# 第 1 章：第一個模型到 OpenAPI

> [!IMPORTANT]
> **本章結論**：Smithy 模型由具名 shapes 加上 traits 組成；`smithy validate` 檢查模型，`smithy build` 產生 OpenAPI。模型只描述契約，執行期的驗證、授權和資料存取都由你的服務實作。

## 1.1 模型由 shapes 和 traits 組成

- **Shape**：具名的模型單位。`string`、`structure`、`operation`、`service` 都是 shape；structure 的欄位稱為 member。
- **Trait**：附加在 shape 或 member 上的規則，例如 `@required`、`@length`、`@http`。

每個 shape 有一個 shape ID，格式為 `namespace#名稱`，例如 `example.products#ProductId`。每個 IDL 檔宣告一個 namespace。

## 1.2 安裝 CLI

Windows 用官方 Scoop bucket 安裝：

```powershell
scoop bucket add smithy-lang https://github.com/smithy-lang/scoop-bucket
scoop install smithy-lang/smithy-cli
smithy --version
```

## 1.3 第一個模型

範例：[`examples/ch01-first-model`](../../examples/ch01-first-model/)。

```smithy
$version: "2"
namespace example.products

use aws.protocols#restJson1                          // ① 引用協定 trait

@restJson1
service ProductService {
    version: "2026-01-01"
    operations: [GetProduct]
}

@readonly
@http(method: "GET", uri: "/products/{productId}")   // ② HTTP method 與路徑
operation GetProduct {
    input: GetProductInput
    output: GetProductOutput
}

@input
structure GetProductInput {
    @required
    @httpLabel                                       // ③ 對應 URI 的 {productId}
    productId: ProductId
}

@output
structure GetProductOutput {
    @required
    name: ProductName
}

@length(min: 1, max: 36)
string ProductId

@length(min: 1, max: 80)
string ProductName
```

- ① `use` 讓檔案可以用短名稱 `restJson1` 引用其他 namespace 的 shape。它只是簡寫，不會載入任何檔案。
- ② 與 ③ 的 HTTP 綁定在[第 4 章](04-http-bindings.md)說明。
- input 與 output 一律寫成具名結構，並標上 `@input`／`@output`。

## 1.4 建置設定決定載入什麼

`smithy-build.json` 決定要讀哪些模型檔（`sources`）、要下載哪些依賴（`maven.dependencies`），以及要執行哪些 plugin：

```json
{
  "version": "1.0",
  "sources": ["model"],
  "maven": {
    "dependencies": [
      "software.amazon.smithy:smithy-openapi:1.75.0",
      "software.amazon.smithy:smithy-aws-traits:1.75.0"
    ]
  },
  "plugins": {
    "openapi": {
      "service": "example.products#ProductService",
      "protocol": "aws.protocols#restJson1",
      "version": "3.0.2",
      "useIntegerType": true
    }
  }
}
```

`useIntegerType: true` 讓 `integer`、`long` 轉成 OpenAPI 的 `integer`；不加時會變成 `number`。本書所有範例都開啟此選項。

```sh
cd examples/ch01-first-model
smithy validate
smithy build
```

OpenAPI 產物位於 `build/smithy/source/openapi/`。

## 1.5 模型只描述契約

`smithy build` 只驗證模型並執行 plugin。它不會產生 Controller，也不會驗證實際的 HTTP 請求；後續各章提到的限制、認證和分頁，都要由服務自行實作或接上 validator。

## 驗收

- `smithy validate` 與 `smithy build` 都成功。
- 在 OpenAPI 產物中找到 `/products/{productId}` 路徑與 `productId` 的長度限制。
- 說出 shape、trait、shape ID 和 `use` 各自代表什麼。

參考：[Smithy CLI](https://smithy.io/2.0/guides/smithy-cli/index.html)、[Converting to OpenAPI](https://smithy.io/2.0/guides/converting-to-openapi.html)

---

← [前言：先建模型，再談實作](00-preface.md) · [目錄](README.md) · [第 2 章：型別與限制](02-types-constraints.md) →
