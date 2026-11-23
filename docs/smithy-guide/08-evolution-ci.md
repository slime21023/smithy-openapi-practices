# 第 8 章：相容性與 CI

> [!IMPORTANT]
> **本章結論**：保留已發布的模型作為 baseline，用 `smithy diff` 比較 PR 模型，CI 依序跑 validate、build、diff，任一失敗就擋下合併。

範例：[`examples/ch08-evolution`](../../examples/ch08-evolution/)。

## 8.1 會破壞消費端的變更

下列變更需要審查，多數會被 Smithy Diff 標為不相容：

- 移除已發布的 shape、member 或 operation。
- 改變 member 的型別。
- 收緊 `@length`、`@range`。
- 改變 HTTP method 或路徑。
- 新增或移除 `@required`、`@default`。
- 移除 enum 或 union 的成員。

新增 enum 或 union 成員雖然被允許，但消費端必須能處理未知值。

## 8.2 用 Smithy Diff 比較模型

```sh
cd examples/ch08-evolution
smithy diff --old baseline/model --new compatible/model
smithy diff --old baseline/model --new candidate/model
```

| 目錄 | 變更 | 結果 |
|---|---|---|
| `baseline` | 已發布的模型 | — |
| `compatible` | 新增 optional output member | 通過 |
| `candidate` | 移除 `GetProduct` | 回報不相容變更 |

## 8.3 CI 依序執行三個檢查

```mermaid
flowchart LR
    PR["PR 模型"] --> V["smithy validate"] --> B["smithy build"] --> D["smithy diff<br/>對照 baseline"]
    D -->|全部通過| OK["可合併"]
    V & B & D -->|任一失敗| X["擋下 PR"]
```

```sh
smithy validate
smithy build
smithy diff --old baseline/model --new model
```

CI 需要先取得主分支上的已發布模型作為 `baseline/model`。破壞性變更要有明確的版本策略並經核准才能合併。

## 驗收

- `compatible` 的 diff 通過，`candidate` 的 diff 被擋下。
- 在 `compatible` 中收緊一個 `@length`，確認 diff 回報不相容。

參考：[Evolving models](https://smithy.io/2.0/guides/evolving-models.html)、[Smithy CLI](https://smithy.io/2.0/guides/smithy-cli/index.html)

---

← [第 7 章：模型驗證規則](07-validation.md) · [目錄](README.md) · [附錄 A：Shapes 與 Traits 速查](appendix-a-traits.md) →
