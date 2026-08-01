module MCProtocol
  class CancelTaskRequestParams
    include JSON::Serializable
    getter taskId : String

    def initialize(@taskId : String)
    end
  end

  # Requests cancellation of a task.
  #
  # Introduced in MCP protocol version 2025-11-25; moved to the tasks extension
  # in 2026-07-28.
  class CancelTaskRequest
    include JSON::Serializable

    getter id : RequestId?
    getter jsonrpc : String = "2.0"
    getter method : String = "tasks/cancel"
    getter params : CancelTaskRequestParams

    def initialize(@params : CancelTaskRequestParams, @id : RequestId? = nil, @jsonrpc : String = "2.0")
    end
  end
end
