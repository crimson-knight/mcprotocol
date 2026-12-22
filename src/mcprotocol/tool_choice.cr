module MCProtocol
  # Controls whether and how the model may call tools during sampling.
  #
  # Introduced in MCP protocol version 2025-11-25 on `CreateMessageRequestParams`.
  struct ToolChoice
    include JSON::Serializable

    # `"auto"` lets the model decide, `"none"` forbids tool calls, `"required"`
    # forces at least one tool call. Defaults to `"auto"` when omitted.
    #
    # Introduced in 2025-11-25.
    getter mode : String?

    # Specifies whether the model may use tools.
    def initialize(@mode : String? = nil)
    end

    # Checks the allowed mode values on the wire.
    def after_initialize : Nil
      if @mode && @mode != "auto" && @mode != "none" && @mode != "required"
        raise JSON::SerializableError.new("invalid mode: #{@mode.inspect}", self.class.to_s, "mode", 0, 0, nil)
      end
    end
  end
end
