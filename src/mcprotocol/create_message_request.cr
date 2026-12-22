module MCProtocol
  # A request to include context from one or more MCP servers (including the caller), to be attached to the prompt. The client MAY ignore this request.
  enum CreateMessageRequestParamsIncludeContext
    AllServers
    None
    ThisServer

    # Emits the camel-case literals used by sampling requests.
    def to_json(builder : JSON::Builder) : Nil
      builder.string(to_s.camelcase(lower: true))
    end
  end

  class CreateMessageRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    property meta : LegacyRequestMetaObject? = nil

    # Tools the client's model may call while servicing this sampling request.
    #
    # Introduced in MCP protocol version 2025-11-25.
    property tools : Array(Tool)? = nil

    # Whether and how the model may call those tools.
    #
    # Introduced in MCP protocol version 2025-11-25.
    property toolChoice : ToolChoice? = nil

    # Present when the client is asking for this request to run as a task.
    #
    # Introduced in MCP protocol version 2025-11-25; removed from core in 2026-07-28.
    property task : TaskMetadata? = nil
    # A request to include context from one or more MCP servers (including the caller), to be attached to the prompt. The client MAY ignore this request.
    getter includeContext : CreateMessageRequestParamsIncludeContext?
    # The maximum number of tokens to sample, as requested by the server. The client MAY choose to sample fewer tokens than requested.
    getter maxTokens : UInt64
    getter messages : Array(SamplingMessage)
    # Optional metadata to pass through to the LLM provider. The format of this metadata is provider-specific.
    getter metadata : JSON::Any?
    # The server's preferences for which model to select. The client MAY ignore these preferences.
    getter modelPreferences : ModelPreferences?
    getter stopSequences : Array(String)?
    # An optional system prompt the server wants to use for sampling. The client MAY modify or omit this prompt.
    getter systemPrompt : String?
    getter temperature : Float64?

    def initialize(@maxTokens : UInt64, @messages : Array(SamplingMessage), @includeContext : CreateMessageRequestParamsIncludeContext? = nil, @metadata : JSON::Any? = nil, @modelPreferences : ModelPreferences? = nil, @stopSequences : Array(String)? = nil, @systemPrompt : String? = nil, @temperature : Float64? = nil)
    end
  end

  # A request from the server to sample an LLM via the client. The client has full discretion over which model to select. The client should also inform the user before beginning sampling, to allow them to inspect the request (human in the loop) and decide whether to approve it.
  class CreateMessageRequest
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    property id : RequestId? = nil
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String?
    getter method : String
    getter params : CreateMessageRequestParams

    def initialize(@params : CreateMessageRequestParams)
      @method = "sampling/createMessage"
    end

    # Guards union dispatch inside the `InputRequest` union, whose sibling
    # `ListRootsRequest` has no required fields and would otherwise match this.
    # Validates the discriminator on decoded messages.
    def after_initialize : Nil
      unless @method == "sampling/createMessage"
        raise JSON::SerializableError.new("expected method \"sampling/createMessage\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
