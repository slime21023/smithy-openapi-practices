# 模型演進與 CI 治理

確保 API 模型在持續迭代中不破壞既有消費端，核心做法是在 CI 串接三個檢查：**驗證（validate）→ 建置（build）→ 相容性比對（diff）**。

## 常見破壞性變更

以下變更通常會破壞既有用戶端，多數會被 `smithy diff` 標記為不相容：

- 移除已發布的 operation、shape 或 member
- 變更 member 的型別
- 收緊約束（如縮小 `@length`、`@range` 或更嚴格的 `@pattern`）
- 變更 `@http` 的 method 或 URI 路徑
- 對既有欄位新增或移除 `@required`、`@default`
- 移除 `enum` 或 `union` 的成員

> [!TIP]
> 新增可選（optional）欄位或新的 `enum` 成員屬於相容變更，但仍應提醒用戶端能容忍未知欄位／值。

## CI 流程

PR 變更模型時，CI 依序執行以下三個步驟，任一失敗即擋下合併：

1. **`smithy validate`**：執行內建檢核與 P10 自訂 validators（遇 `DANGER` / `ERROR` 即失敗）。
2. **`smithy build`**：檢核 `@examples` 並產出 OpenAPI 3.1.0。
3. **`smithy diff`**：與主分支（`main`）已發布的 baseline 模型比對相容性。

```sh
# 1. 執行內建檢核與 P10 自訂 validators（DANGER/ERROR 即失敗）
smithy validate

# 2. 檢核 @examples 並產出 OpenAPI 3.1.0
smithy build

# 3. 與主分支已發布的 baseline 模型比對相容性
smithy diff --old baseline/model --new model
```

實務上可在 CI 中先 `git checkout origin/main -- examples/weather-api/model`（或下載上次發布的模型產物）作為 `baseline/model`，再執行 `smithy diff`。若確需破壞性變更，應透過 API 版本升級並經審查核准。

---

回到 [README](../README.md) · [受眾投影](projections.md)
