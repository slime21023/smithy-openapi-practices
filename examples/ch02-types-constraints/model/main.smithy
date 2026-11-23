$version: "2"
namespace example.products

@length(min: 1, max: 36)
string ProductId

@length(min: 1, max: 64)
@pattern("^[A-Z][A-Za-z0-9-]*$")
string ProductName

@range(min: 1, max: 1000)
integer PageSize

enum ProductState {
    ACTIVE
    ARCHIVED
}

intEnum Priority {
    LOW = 1
    NORMAL = 2
    HIGH = 3
}

@length(max: 20)
list Tags {
    @length(min: 1, max: 32)
    member: String
}

map Labels {
    key: String
    value: String
}

structure Product {
    @required
    productId: ProductId

    @required
    name: ProductName

    @default("ACTIVE")
    state: ProductState

    priority: Priority
    tags: Tags
    labels: Labels
}
