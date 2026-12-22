module MCProtocol
  # Declares how a tool relates to the (experimental) task execution model.
  #
  # Introduced in MCP protocol version 2025-11-25 on `Tool#execution`.
  # Removed from `Tool` in 2026-07-28, which moved tasks out of the core protocol
  # into the `io.modelcontextprotocol/tasks` extension. Retained here so that
  # 2025-11-25 peers remain representable.
  struct ToolExecution
    include JSON::Serializable

    # Whether calling this tool as a task is `"forbidden"`, `"optional"` or
    # `"required"`. Defaults to `"forbidden"` when omitted.
    #
    # Introduced in 2025-11-25; removed in 2026-07-28.
    getter taskSupport : String?

    # Declares whether the tool supports tasks.
    def initialize(@taskSupport : String? = nil)
    end

    # Checks the allowed taskSupport values on the wire.
    def after_initialize : Nil
      if @taskSupport && @taskSupport != "forbidden" && @taskSupport != "optional" && @taskSupport != "required"
        raise JSON::SerializableError.new("invalid taskSupport: #{@taskSupport.inspect}", self.class.to_s, "taskSupport", 0, 0, nil)
      end
    end
  end
end
