$version: "2"
namespace example.products

use aws.protocols#restJson1

@restJson1
service ProductService {
    version: "2026-01-01"
    operations: [GetProduct, ListProducts, CreateProduct, UploadProductData]
}

@readonly
@http(method: "GET", uri: "/products/{productId}")
operation GetProduct {
    input: GetProductInput
    output: GetProductOutput
    errors: [ProductNotFound]
}

@readonly
@paginated(inputToken: "nextToken", outputToken: "nextToken", pageSize: "pageSize", items: "items")
@http(method: "GET", uri: "/products")
operation ListProducts {
    input: ListProductsInput
    output: ListProductsOutput
}

@http(method: "POST", uri: "/products")
operation CreateProduct {
    input: CreateProductInput
    output: CreateProductOutput
}

@idempotent
@http(method: "PUT", uri: "/products/{productId}/data")
operation UploadProductData {
    input: UploadProductDataInput
}

@input
structure GetProductInput {
    @required
    @httpLabel
    productId: ProductId

    @httpQuery("includeHistory")
    includeHistory: Boolean
}

@output
structure GetProductOutput {
    @required
    product: ProductSummary

    @httpHeader("ETag")
    etag: String
}

@input
structure ListProductsInput {
    @httpQuery("nextToken")
    nextToken: String

    @httpQuery("pageSize")
    pageSize: PageSize
}

@output
structure ListProductsOutput {
    nextToken: String

    @required
    items: ProductSummaryList
}

@input
structure CreateProductInput {
    @required
    name: ProductName
}

@output
structure CreateProductOutput {
    @required
    product: ProductSummary
}

@input
structure UploadProductDataInput {
    @required
    @httpLabel
    productId: ProductId

    @httpHeader("Content-Type")
    contentType: String

    @required
    @httpPayload
    content: Blob
}

@length(min: 1, max: 36)
string ProductId

@length(min: 1, max: 80)
string ProductName

@range(min: 1, max: 100)
integer PageSize

list ProductSummaryList {
    member: ProductSummary
}

structure ProductSummary {
    @required
    productId: ProductId
    @required
    name: ProductName
}

@error("client")
@httpError(404)
structure ProductNotFound {
    message: String
}
