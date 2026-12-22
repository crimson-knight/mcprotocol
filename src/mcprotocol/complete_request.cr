module MCProtocol
  # The argument's information
  class CompleteRequestParamsArgument
    include JSON::Serializable
    # The name of the argument
    getter name : String
    # The value of the argument to use for completion matching.
    getter value : String

    def initialize(@name : String, @value : String)
    end
  end

  class CompleteRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    property meta : RequestMetadata? = nil

    # The argument's information
    getter argument : CompleteRequestParamsArgument

    # Additional context to help with completion
    getter context : Hash(String, JSON::Any)?

    # Reference to the prompt or resource template for completion
    getter ref : PromptReference | ResourceTemplateReference

    def initialize(@argument : CompleteRequestParamsArgument, @ref : PromptReference | ResourceTemplateReference, @context : Hash(String, JSON::Any)? = nil, @meta : RequestMetadata? = nil)
    end
  end

  # A request from the client to the server, to ask for completion options.
  class CompleteRequest
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    property id : RequestId? = nil
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "completion/complete"
    getter params : CompleteRequestParams

    def initialize(@params : CompleteRequestParams)
    end
  end
end
