$version: "2"
namespace example.products

service ProductService {
    version: "2026-01-01"
    operations: [CreateProduct]
}

operation CreateProduct {
    input: CreateProductInput
}

@input
structure CreateProductInput {
    name: String
}
