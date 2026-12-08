$version: "2"

namespace example.weather

// Meta 分組的 operation 都套用此 mixin。
@mixin
@tags(["Meta"])
operation MetaOperation {}

/// 服務健康檢查。
@readonly
@http(method: "GET", uri: "/health")
operation GetHealth with [MetaOperation, PublicOperation] {
    input := {}

    output := {
        /// 服務狀態（例如 `ok`）。
        @required
        status: String
    }
}
