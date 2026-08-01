module MCProtocol
  # Returned instead of the normal result when a request was accepted for task
  # execution.
  #
  # Introduced in MCP protocol version 2025-11-25; removed from core in 2026-07-28.
  class CreateTaskResult
    include JSON::Serializable

    getter _meta : JSON::Any?

    # The task the server created.
    #
    # Introduced in 2025-11-25.
    getter task : Task

    def initialize(@task : Task, @_meta : JSON::Any? = nil)
    end
  end
end
