module MCProtocol
  # Requests asynchronous task execution and an optional retention time.
  #
  # Introduced in MCP protocol version 2025-11-25; removed from core in 2026-07-28.
  struct TaskMetadata
    include JSON::Serializable

    # Requested time-to-live in milliseconds for the task record after it reaches
    # a terminal state.
    #
    # Introduced in 2025-11-25.
    getter ttl : UInt64?

    # Requests a retention time in milliseconds.
    def initialize(@ttl : UInt64? = nil)
    end
  end
end
