$version: "2"
namespace example.products

use aws.protocols#restJson1

@restJson1
service ProductService {
    version: "2026-01-01"
    operations: [GetProduct]
}

@readonly
@http(method: "GET", uri: "/products/{productId}")
operation GetProduct {
    input: GetProductInput
    output: GetProductOutput
}

@input
structure GetProductInput {
    @required
    @httpLabel
    productId: ProductId
}

@output
structure GetProductOutput {
    @required
    name: ProductName
}

@length(min: 1, max: 36)
string ProductId

@length(min: 1, max: 80)
string ProductName
