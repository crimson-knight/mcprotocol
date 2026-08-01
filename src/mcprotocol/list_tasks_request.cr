module MCProtocol
  # Lists the tasks known to the server.
  #
  # Introduced in MCP protocol version 2025-11-25. Removed in 2026-07-28: the
  # redesigned tasks extension dropped `tasks/list`.
  class ListTasksRequest
    include JSON::Serializable

    getter id : RequestId?
    getter jsonrpc : String = "2.0"
    getter method : String = "tasks/list"
    getter params : PaginatedRequestParams?

    def initialize(@params : PaginatedRequestParams? = nil, @id : RequestId? = nil, @jsonrpc : String = "2.0")
    end
  end
end
