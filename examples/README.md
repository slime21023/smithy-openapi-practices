# Smithy 範例專案

每個 `chXX-*` 目錄是獨立的 Smithy 專案，模型在 `model/`，各自有 `smithy-build.json`。第 1、4、5、6 章會產出 OpenAPI；第 7 章使用 `smithy-linters`。

| 目錄 | 章節 |
|---|---|
| [`ch01-first-model`](ch01-first-model/) | 第一個模型與 OpenAPI |
| [`ch02-types-constraints`](ch02-types-constraints/) | 型別與限制 |
| [`ch03-domain-operations`](ch03-domain-operations/) | union、mixin、resource、錯誤 |
| [`ch04-http-bindings`](ch04-http-bindings/) | HTTP 綁定、分頁、上傳 |
| [`ch05-docs-openapi`](ch05-docs-openapi/) | 文件與 `@examples` |
| [`ch06-auth-audiences`](ch06-auth-audiences/) | 認證與 public／internal 投影 |
| [`ch07-validation`](ch07-validation/) | 驗證規則與 `invalid/` 反例 |
| [`ch08-evolution`](ch08-evolution/) | Smithy Diff：baseline／compatible／candidate |

## 版本基線

- Smithy CLI、Maven plugins、linters：`1.75.0`（同一版）
- OpenAPI：`3.0.2`

升級時先核對 [Smithy CLI releases](https://github.com/smithy-lang/smithy/releases)，再對所有範例重新執行批次驗證。

## 驗證全部專案

在 repository 根目錄執行 PowerShell：

```powershell
$examplesRoot = Resolve-Path examples
Get-ChildItem -Path $examplesRoot -Directory -Filter 'ch*' | ForEach-Object {
    Push-Location $_.FullName
    try {
        smithy validate
        if ($LASTEXITCODE -ne 0) { throw "validate failed: $($_.Name)" }
        smithy build
        if ($LASTEXITCODE -ne 0) { throw "build failed: $($_.Name)" }
    } finally {
        Pop-Location
    }
}
```

## 預期失敗的範例

`ch07-validation/invalid/` 預期驗證失敗，不要放進正常來源。在該目錄執行 `smithy validate`，輸出應包含 `MissingOperationDocumentation` 和 `ListOperationWithoutPagination`。

在 `ch08-evolution/` 比較三份模型：

```sh
smithy diff --old baseline/model --new compatible/model
smithy diff --old baseline/model --new candidate/model
```

第一條預期通過；第二條因移除 `GetProduct` 而回報不相容變更。
