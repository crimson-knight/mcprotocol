module MCProtocol
  # Controls whether and how the model may call tools during sampling.
  #
  # Introduced in MCP protocol version 2025-11-25 on `CreateMessageRequestParams`.
  class ToolChoice
    include JSON::Serializable

    # `"auto"` lets the model decide, `"none"` forbids tool calls, `"required"`
    # forces at least one tool call. Defaults to `"auto"` when omitted.
    #
    # Introduced in 2025-11-25.
    getter mode : String?

    def initialize(@mode : String? = nil)
    end
  end
end
