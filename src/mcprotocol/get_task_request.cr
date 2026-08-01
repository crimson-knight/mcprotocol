module MCProtocol
  class GetTaskRequestParams
    include JSON::Serializable
    getter taskId : String

    def initialize(@taskId : String)
    end
  end

  # Polls the current state of a task.
  #
  # Introduced in MCP protocol version 2025-11-25. Survives into the 2026-07-28
  # tasks *extension*, but is no longer part of the core protocol.
  class GetTaskRequest
    include JSON::Serializable

    getter id : RequestId?
    getter jsonrpc : String = "2.0"
    getter method : String = "tasks/get"
    getter params : GetTaskRequestParams

    def initialize(@params : GetTaskRequestParams, @id : RequestId? = nil, @jsonrpc : String = "2.0")
    end
  end
end
