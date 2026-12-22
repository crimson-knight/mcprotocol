module MCProtocol
  # Identifies the task to poll.
  class GetTaskRequestParams
    include JSON::Serializable
    getter taskId : String

    # Identifies the task to poll.
    def initialize(@taskId : String)
    end
  end

  # Polls the current state of a task.
  #
  # Introduced in MCP protocol version 2025-11-25. Survives into the 2026-07-28
  # tasks *extension*, but is no longer part of the core protocol.
  class GetTaskRequest
    include JSON::Serializable

    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter method : String
    getter params : GetTaskRequestParams

    # Requests the current state of a task.
    def initialize(@params : GetTaskRequestParams, @id : RequestId, @jsonrpc : String = "2.0")
      @method = "tasks/get"
    end

    # Checks the method discriminator before accepting the message.
    def after_initialize : Nil
      unless @method == "tasks/get"
        raise JSON::SerializableError.new("expected method \"tasks/get\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
