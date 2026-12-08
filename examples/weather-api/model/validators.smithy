$version: "2"

metadata validators = [
    {
        name: "EmitEachSelector"
        id: "OperationMissingTags"
        message: "每個 operation 都要有 @tags（請套用該 resource 的 operation mixin）"
        configuration: {
            selector: "operation:not([trait|mixin]):not([trait|tags])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "OperationMissingDocs"
        message: "每個 operation 都要有文件說明"
        configuration: {
            selector: "operation:not([trait|mixin]):not([trait|documentation])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "OperationMissingHttp"
        message: "每個 operation 都要有 @http"
        configuration: {
            selector: "operation:not([trait|mixin]):not([trait|http])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "ErrorMissingHttpError"
        message: "每個錯誤都要有 @httpError"
        configuration: {
            selector: "structure[trait|error]:not([trait|httpError])"
        }
    }
    {
        name: "EmitEachSelector"
        id: "WriteOperationMustBeAuthed"
        message: "寫入類 operation 不可設為公開端點"
        severity: "DANGER"
        configuration: {
            selector: "operation:not([trait|mixin]):not([trait|readonly])[trait|auth|(length) = 0]"
        }
    }
]
