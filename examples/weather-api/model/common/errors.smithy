$version: "2"

namespace example.weather

// 所有錯誤回應共用的 body。
@mixin
structure ErrorBody {
    /// 機器可讀的錯誤代碼。
    @required
    code: String

    /// 給人看的錯誤訊息。
    @required
    message: String
}

/// 找不到指定的資源。
@error("client")
@httpError(404)
structure NotFound with [ErrorBody] {}

/// 未提供有效身分驗證憑證。
@error("client")
@httpError(401)
structure Unauthorized with [ErrorBody] {}

/// 已驗證身分，但權限不足。
@error("client")
@httpError(403)
structure Forbidden with [ErrorBody] {}

/// 伺服器內部錯誤。
@error("server")
@httpError(500)
structure InternalError with [ErrorBody] {}
