module MCProtocol
  # Identifies the lifecycle state of an augmented task.
  #
  # Introduced in MCP protocol version 2025-11-25. In 2026-07-28 tasks moved out
  # of the core protocol into the `io.modelcontextprotocol/tasks` extension; this
  # type is retained so 2025-11-25 peers stay representable.
  enum TaskStatus
    Working
    InputRequired
    Completed
    Failed
    Cancelled
  end
end
