module MCProtocol
  # Identifies the task to cancel.
  class CancelTaskRequestParams
    include JSON::Serializable
    getter taskId : String

    # Names the task to cancel.
    def initialize(@taskId : String)
    end
  end

  # Requests cancellation of a task.
  #
  # Introduced in MCP protocol version 2025-11-25; moved to the tasks extension
  # in 2026-07-28.
  class CancelTaskRequest
    include JSON::Serializable

    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter method : String
    getter params : CancelTaskRequestParams

    # Requests cancellation for the identified task.
    def initialize(@params : CancelTaskRequestParams, @id : RequestId, @jsonrpc : String = "2.0")
      @method = "tasks/cancel"
    end

    # Checks the method discriminator before accepting the message.
    def after_initialize : Nil
      unless @method == "tasks/cancel"
        raise JSON::SerializableError.new("expected method \"tasks/cancel\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
