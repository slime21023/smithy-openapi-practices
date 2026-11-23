$version: "2"
namespace example.products

use aws.protocols#restJson1

@title("Product API")
@restJson1
service ProductService {
    version: "2026-01-01"
    operations: [GetProduct]
}

/// Return a product by its identifier.
@readonly
@http(method: "GET", uri: "/products/{productId}")
operation GetProduct {
    input: GetProductInput
    output: GetProductOutput
    errors: [ProductNotFound]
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
    product: ProductSummary
}

apply GetProduct @examples([
    {
        title: "Read a product"
        input: { productId: "p-123" }
        output: { product: { productId: "p-123", name: "Keyboard" } }
    }
    {
        title: "Product does not exist"
        input: { productId: "missing" }
        error: {
            shapeId: ProductNotFound
            content: { message: "Product not found" }
        }
    }
])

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

@length(min: 1, max: 36)
string ProductId

@length(min: 1, max: 80)
string ProductName
