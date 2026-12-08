$version: "2"

metadata validators = [
    {
        name: "EmitEachSelector"
        id: "OperationMissingTags"
        message: "Every operation must have @tags (apply the resource's operation mixin)."
        configuration: {
            selector: "operation:not([trait|mixin]):not([trait|tags])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "OperationMissingDocs"
        message: "Every operation must have documentation."
        configuration: {
            selector: "operation:not([trait|mixin]):not([trait|documentation])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "OperationMissingHttp"
        message: "Every operation must have @http."
        configuration: {
            selector: "operation:not([trait|mixin]):not([trait|http])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "ErrorMissingHttpError"
        message: "Every error structure must have @httpError."
        configuration: {
            selector: "structure[trait|error]:not([trait|httpError])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "WriteOperationMustBeAuthed"
        message: "Write operations must not be public (@auth([]))."
        severity: "DANGER"
        configuration: {
            selector: "operation:not([trait|mixin]):not([trait|readonly])[trait|auth|(length) = 0]"
        }
    }
]
