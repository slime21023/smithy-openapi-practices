$version: "2"

namespace example.weather.invalid

// 故意違反 5 條 validator 規則的反例，用於驗證 P10 守門機制。

// 違反：ErrorMissingHttpError（缺少 @httpError）
@error("client")
structure BadError {
    message: String
}

// 違反：OperationMissingTags、OperationMissingDocs、OperationMissingHttp
operation BrokenRead {}

/// 故意將寫入類 operation 設為公開端點。
// 違反：WriteOperationMustBeAuthed（非 @readonly 卻標註 @auth([])）
@tags(["City"])
@auth([])
@http(method: "POST", uri: "/cities/reset")
operation PublicWrite {
    input := {}
    output := {}
}
