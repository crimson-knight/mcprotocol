module MCProtocol
  # Opt-in marker a client attaches to a request to ask that it be executed as a
  # task rather than answered inline.
  #
  # Introduced in MCP protocol version 2025-11-25; removed from core in 2026-07-28.
  class TaskMetadata
    include JSON::Serializable

    # Requested time-to-live in milliseconds for the task record after it reaches
    # a terminal state.
    #
    # Introduced in 2025-11-25.
    getter ttl : Int64?

    def initialize(@ttl : Int64? = nil)
    end
  end
end
