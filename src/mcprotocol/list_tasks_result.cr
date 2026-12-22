module MCProtocol
  # Returns the result of a `tasks/list` request.
  #
  # Introduced in MCP protocol version 2025-11-25; removed in 2026-07-28.
  class ListTasksResult
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : MetaObject?
    getter tasks : Array(Task)
    getter nextCursor : String?

    # Pairs a page of tasks with its continuation cursor.
    def initialize(@tasks : Array(Task), @meta : MetaObject? = nil, @nextCursor : String? = nil)
    end
  end
end
