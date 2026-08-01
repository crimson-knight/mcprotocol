module MCProtocol
  # A long-running unit of work the server is executing on the client's behalf.
  #
  # Introduced in MCP protocol version 2025-11-25. Removed from the core protocol
  # in 2026-07-28, which moved tasks into the `io.modelcontextprotocol/tasks`
  # extension (polling via `tasks/get` plus a new `tasks/update`, with
  # `tasks/result` and `tasks/list` dropped). Retained here so this shard can
  # still speak 2025-11-25.
  class Task
    include JSON::Serializable

    # The server-assigned identifier for this task.
    #
    # Introduced in 2025-11-25.
    getter taskId : String

    # The current lifecycle state.
    #
    # Introduced in 2025-11-25.
    getter status : TaskStatus

    # ISO 8601 creation timestamp.
    #
    # Introduced in 2025-11-25.
    getter createdAt : String

    # ISO 8601 timestamp of the most recent status change.
    #
    # Introduced in 2025-11-25.
    getter lastUpdatedAt : String

    # Milliseconds the task record remains retrievable after reaching a terminal
    # state. Explicitly nullable: `null` means retained indefinitely, so it is
    # always emitted.
    #
    # Introduced in 2025-11-25.
    @[JSON::Field(emit_null: true)]
    getter ttl : Int64?

    # Hint, in milliseconds, for how long the client should wait before polling
    # `tasks/get` again.
    #
    # Introduced in 2025-11-25.
    getter pollInterval : Int64?

    # Human-readable detail about the current status.
    #
    # Introduced in 2025-11-25.
    getter statusMessage : String?

    def initialize(@taskId : String, @status : TaskStatus, @createdAt : String, @lastUpdatedAt : String, @ttl : Int64? = nil, @pollInterval : Int64? = nil, @statusMessage : String? = nil)
    end
  end
end
