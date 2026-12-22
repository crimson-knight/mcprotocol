module MCProtocol
  # Identifies the task whose output is requested.
  class GetTaskPayloadRequestParams
    include JSON::Serializable
    getter taskId : String

    # Identifies the completed task.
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

    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter method : String
    getter params : GetTaskPayloadRequestParams

    # Requests the result of a completed task.
    def initialize(@params : GetTaskPayloadRequestParams, @id : RequestId, @jsonrpc : String = "2.0")
      @method = "tasks/result"
    end

    # Checks the method discriminator before accepting the message.
    def after_initialize : Nil
      unless @method == "tasks/result"
        raise JSON::SerializableError.new("expected method \"tasks/result\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
