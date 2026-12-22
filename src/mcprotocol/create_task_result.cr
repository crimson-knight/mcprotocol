module MCProtocol
  # Returned instead of the normal result when a request was accepted for task
  # execution.
  #
  # Introduced in MCP protocol version 2025-11-25; removed from core in 2026-07-28.
  class CreateTaskResult
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : MetaObject?

    # The task the server created.
    #
    # Introduced in 2025-11-25.
    getter task : Task

    # Returns a newly created task with optional metadata.
    def initialize(@task : Task, @meta : MetaObject? = nil)
    end
  end
end
