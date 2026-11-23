$version: "2"
metadata validators = [
    {
        name: "StandardOperationVerb"
        configuration: {
            verbs: ["Create", "Delete", "Get", "List", "Update"]
        }
    }
    {
        name: "EmitEachSelector"
        id: "MissingOperationDocumentation"
        configuration: {
            messageTemplate: "Operation `@{id}` needs documentation."
            selector: "operation :not([trait|documentation])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "ListOperationWithoutPagination"
        configuration: {
            messageTemplate: "List operation `@{id}` must use @@paginated."
            selector: "operation[id|name^=List] :not([trait|paginated])"
        }
    }
]

namespace example.products

@length(min: 1, max: 36)
string ProductId

/// List products using a continuation token.
@readonly
@paginated(inputToken: "nextToken", outputToken: "nextToken", items: "items")
operation ListProducts {
    input: ListProductsInput
    output: ListProductsOutput
}

@input
structure ListProductsInput {
    nextToken: String
}

@output
structure ListProductsOutput {
    nextToken: String
    @required
    items: ProductIdList
}

list ProductIdList {
    member: ProductId
}
