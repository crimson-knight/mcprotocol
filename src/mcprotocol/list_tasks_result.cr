module MCProtocol
  # The server's response to a `tasks/list` request.
  #
  # Introduced in MCP protocol version 2025-11-25; removed in 2026-07-28.
  class ListTasksResult
    include JSON::Serializable

    getter _meta : JSON::Any?
    getter tasks : Array(Task)
    getter nextCursor : String?

    def initialize(@tasks : Array(Task), @_meta : JSON::Any? = nil, @nextCursor : String? = nil)
    end
  end
end
