module MCProtocol
  # Identifies the task a server-initiated request belongs to, carried in `_meta`
  # under the `io.modelcontextprotocol/related-task` key.
  #
  # Introduced in MCP protocol version 2025-11-25; removed from core in 2026-07-28.
  struct RelatedTaskMetadata
    include JSON::Serializable

    # The id of the task this message relates to.
    #
    # Introduced in 2025-11-25.
    getter taskId : String

    # Links a request to its parent task.
    def initialize(@taskId : String)
    end
  end
end
