module MCProtocol
  # Requests a tool invocation inside a sampling message.
  #
  # Introduced in MCP protocol version 2025-11-25 together with `tools` and
  # `toolChoice` on `CreateMessageRequestParams`, which let a server delegate an
  # agentic tool loop to the client's model.
  class ToolUseContent
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : Hash(String, JSON::Any)?

    # Correlation id echoed back by the matching `ToolResultContent#toolUseId`.
    #
    # Introduced in 2025-11-25.
    getter id : String

    # The name of the tool the model wants to call.
    #
    # Introduced in 2025-11-25.
    getter name : String

    # The arguments for the call, conforming to the tool's `inputSchema`.
    #
    # Introduced in 2025-11-25.
    getter input : Hash(String, JSON::Any)

    getter type : String

    # Identifies a tool call and its arguments.
    def initialize(@id : String, @name : String, @input : Hash(String, JSON::Any), @type : String = "tool_use", @meta : Hash(String, JSON::Any)? = nil)
    end

    # Validates the discriminator on decoded messages.
    def after_initialize : Nil
      unless @type == "tool_use"
        raise JSON::SerializableError.new("expected type \"tool_use\", got #{@type.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
