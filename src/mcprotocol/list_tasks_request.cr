module MCProtocol
  # Lists the tasks known to the server.
  #
  # Introduced in MCP protocol version 2025-11-25. Removed in 2026-07-28: the
  # redesigned tasks extension dropped `tasks/list`.
  class ListTasksRequest
    include JSON::Serializable

    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter method : String
    getter params : PaginatedRequestParams?

    # Requests one page of tasks.
    def initialize(@params : PaginatedRequestParams?, @id : RequestId, @jsonrpc : String = "2.0")
      @method = "tasks/list"
    end

    # Checks the method discriminator before accepting the message.
    def after_initialize : Nil
      unless @method == "tasks/list"
        raise JSON::SerializableError.new("expected method \"tasks/list\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
