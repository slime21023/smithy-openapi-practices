# 範例專案

對應 [README.md](../README.md) 中 P1–P10 設計模式的可執行範例。

| 目錄 | 說明 | 預期結果 |
| --- | --- | --- |
| [`weather-api`](weather-api/) | 完整實作 P1–P10 的 Weather API 模型，產出 OpenAPI 3.1.0 | `smithy validate` / `smithy build` 通過 |
| [`weather-api-invalid`](weather-api-invalid/) | 故意違反 P10 五條 validator 規則的反例 | `smithy validate` 回報 5 筆 `DANGER` 並失敗 |

## 版本基線

- Smithy CLI、`smithy-openapi`、`smithy-aws-traits`：`1.75.0`
- OpenAPI：`3.1.0`

## 建置與驗證

驗證並產出 OpenAPI 3.1.0 文件（產物位於 `examples/weather-api/build/smithy/source/openapi/Weather.openapi.json`）：

```sh
cd examples/weather-api
smithy validate
smithy build
```

驗證 P10 守門規則（預期以非零結束碼失敗，並回報 `ErrorMissingHttpError`、`OperationMissingTags`、`OperationMissingDocs`、`OperationMissingHttp`、`WriteOperationMustBeAuthed`）：

```sh
cd examples/weather-api-invalid
smithy validate
```
