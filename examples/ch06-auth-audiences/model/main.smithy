$version: "2"
namespace example.products

use aws.protocols#restJson1

@restJson1
@httpBearerAuth
@auth([httpBearerAuth])
service ProductService {
    version: "2026-01-01"
    operations: [GetProductDetail, GetProductAudit, HealthCheck]
}

@readonly
@http(method: "GET", uri: "/products/{productId}")
operation GetProductDetail {
    input: GetProductDetailInput
    output: GetProductDetailOutput
}

@internal
@readonly
@http(method: "GET", uri: "/internal/products/{productId}/audit")
operation GetProductAudit {
    input: GetProductAuditInput
    output: GetProductAuditOutput
}

@auth([])
@readonly
@http(method: "GET", uri: "/health")
operation HealthCheck {}

@input
structure GetProductDetailInput {
    @required
    @httpLabel
    productId: ProductId
}

@output
structure GetProductDetailOutput {
    @required
    detail: ProductDetail
}

structure ProductDetail {
    @required
    productId: ProductId

    @required
    name: String

    @internal
    costNotes: String
}

@input
structure GetProductAuditInput {
    @required
    @httpLabel
    productId: ProductId
}

@output
structure GetProductAuditOutput {
    @required
    auditRecord: String
}

@length(min: 1, max: 36)
string ProductId
