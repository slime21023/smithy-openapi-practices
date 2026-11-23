$version: "2"
namespace example.products

service ProductService {
    version: "2026-01-01"
    operations: [GetProduct, CreateProduct]
}

@readonly
operation GetProduct {
    input: GetProductInput
    output: GetProductOutput
}

operation CreateProduct {
    input: CreateProductInput
}

@input
structure GetProductInput {
    @required
    productId: ProductId
}

@output
structure GetProductOutput {
    @required
    name: String
    description: String
}

@input
structure CreateProductInput {
    name: String
}

@length(min: 1, max: 36)
string ProductId
