module MCProtocol
  class GetTaskPayloadRequestParams
    include JSON::Serializable
    getter taskId : String

    def initialize(@taskId : String)
    end
  end

  # Retrieves the actual result of a completed task.
  #
  # Introduced in MCP protocol version 2025-11-25 as `tasks/result`. Removed in
  # 2026-07-28: the redesigned tasks extension replaced this blocking call with
  # polling via `tasks/get`.
  class GetTaskPayloadRequest
    include JSON::Serializable

    getter id : RequestId?
    getter jsonrpc : String = "2.0"
    getter method : String = "tasks/result"
    getter params : GetTaskPayloadRequestParams

    def initialize(@params : GetTaskPayloadRequestParams, @id : RequestId? = nil, @jsonrpc : String = "2.0")
    end
  end
end
