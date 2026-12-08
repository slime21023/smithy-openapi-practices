$version: "2"

namespace example.weather

// 列表類 operation 的分頁輸入。
@mixin
structure PaginatedInput {
    /// 上一頁回傳的 nextToken。
    @httpQuery("nextToken")
    nextToken: String

    /// 每頁筆數。
    @httpQuery("limit")
    @range(min: 1, max: 100)
    limit: Integer
}

// 列表類 operation 的分頁輸出。
@mixin
structure PaginatedOutput {
    /// 下一頁的 token；沒有下一頁時省略。
    nextToken: String
}
