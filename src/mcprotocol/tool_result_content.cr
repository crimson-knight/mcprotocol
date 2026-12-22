module MCProtocol
  # Returns the outcome of a tool call to the model.
  #
  # Introduced in MCP protocol version 2025-11-25.
  class ToolResultContent
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : Hash(String, JSON::Any)?

    # The `ToolUseContent#id` this result answers.
    #
    # Introduced in 2025-11-25.
    getter toolUseId : String

    # The content produced by the tool.
    #
    # Introduced in 2025-11-25.
    getter content : Array(ContentBlock)

    # Whether the tool call ended in an error. Absent means success.
    #
    # Introduced in 2025-11-25.
    getter isError : Bool?

    @[JSON::Field(ignore: true)]
    @structuredContent_present : Bool = false

    # Structured output conforming to the tool's `outputSchema`, if it defines one.
    #
    # Introduced in 2025-11-25.
    @[JSON::Field(presence: true, emit_null: true, ignore_serialize: !@structuredContent_present && @structuredContent.nil?)]
    getter structuredContent : JSON::Any?

    getter type : String

    # Links output to a sampling tool call.
    def initialize(@toolUseId : String, @content : Array(ContentBlock), @isError : Bool? = nil, @structuredContent : JSON::Any? = nil, @type : String = "tool_result", @meta : Hash(String, JSON::Any)? = nil)
    end

    # Validates the discriminator on decoded messages.
    def after_initialize : Nil
      unless @type == "tool_result"
        raise JSON::SerializableError.new("expected type \"tool_result\", got #{@type.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
