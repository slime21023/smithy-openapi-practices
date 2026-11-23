$version: "2"
namespace example.products

service ProductService {
    version: "2026-01-01"
    resources: [Product]
}

resource Product {
    identifiers: { productId: ProductId }
    create: CreateProduct
    read: GetProduct
    update: UpdateProduct
    delete: DeleteProduct
    list: ListProducts
}

// --- Operations ---

operation CreateProduct {
    input: CreateProductInput
    output: CreateProductOutput
    errors: [ProductServiceUnavailable]
}

@readonly
operation GetProduct {
    input: GetProductInput
    output: GetProductOutput
    errors: [ProductNotFound, ProductServiceUnavailable]
}

operation UpdateProduct {
    input: UpdateProductInput
    output: UpdateProductOutput
    errors: [ProductNotFound, ProductServiceUnavailable]
}

@idempotent
operation DeleteProduct {
    input: DeleteProductInput
    errors: [ProductNotFound, ProductServiceUnavailable]
}

@readonly
operation ListProducts {
    input: ListProductsInput
    output: ListProductsOutput
}

// --- Inputs and outputs ---

@input
structure CreateProductInput {
    @required
    name: ProductName

    @required
    pricing: PricingPlan
}

@output
structure CreateProductOutput {
    @required
    productId: ProductId
}

@input
structure GetProductInput {
    @required
    productId: ProductId
}

@output
structure GetProductOutput with [AuditFields] {
    @required
    productId: ProductId

    @required
    name: ProductName

    @required
    pricing: PricingPlan
}

@input
structure UpdateProductInput {
    @required
    productId: ProductId

    name: ProductName
    pricing: PricingPlan
}

@output
structure UpdateProductOutput with [AuditFields] {
    @required
    productId: ProductId

    @required
    name: ProductName

    @required
    pricing: PricingPlan
}

@input
structure DeleteProductInput {
    @required
    productId: ProductId
}

@input
structure ListProductsInput {}

@output
structure ListProductsOutput {
    @required
    products: ProductSummaryList
}

// --- Domain shapes ---

@mixin
structure AuditFields {
    createdAt: Timestamp
    updatedAt: Timestamp
}

union PricingPlan {
    flat: FlatPrice
    perUnit: PerUnitPrice
}

structure FlatPrice {
    @required
    price: PriceCents
}

structure PerUnitPrice {
    @required
    unitPrice: PriceCents

    @required
    minimumUnits: Integer
}

structure ProductSummary {
    @required
    productId: ProductId

    @required
    name: ProductName
}

list ProductSummaryList {
    member: ProductSummary
}

// --- Errors ---

@error("client")
@httpError(404)
structure ProductNotFound {
    message: String
}

@error("server")
@httpError(503)
structure ProductServiceUnavailable {
    message: String
}

// --- Simple shapes ---

@length(min: 1, max: 36)
string ProductId

@length(min: 1, max: 80)
string ProductName

@range(min: 0)
integer PriceCents
