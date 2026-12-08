$version: "2"

namespace example.weather

// 公開端點：不需身分驗證。
@mixin
@auth([])
operation PublicOperation {}

// 一般端點：接受 Bearer 或 API Key，自動帶入 401/403。
@mixin
operation AuthenticatedOperation {
    errors: [Unauthorized, Forbidden]
}

// 管理端點：僅接受 Bearer token。
@mixin
@auth([httpBearerAuth])
operation AdminOperation {
    errors: [Unauthorized, Forbidden]
}
