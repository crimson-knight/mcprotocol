module MCProtocol
  class GetPromptRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    property meta : RequestMetadata? = nil

    # The client's answers to a previous `InputRequiredResult`, keyed as the
    # server keyed them.
    #
    # Introduced in MCP protocol version 2026-07-28 (Multi Round-Trip Requests).
    property inputResponses : InputResponses? = nil

    # Opaque state echoed back from a previous `InputRequiredResult`, so the
    # server can correlate the retry without a session.
    #
    # Introduced in MCP protocol version 2026-07-28.
    property requestState : String? = nil
    # Arguments to use for templating the prompt.
    getter arguments : JSON::Any?
    # The name of the prompt or prompt template.
    getter name : String

    def initialize(@name : String, @arguments : JSON::Any? = nil, @meta : RequestMetadata? = nil)
    end
  end

  # Used by the client to get a prompt provided by the server.
  class GetPromptRequest
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    property id : RequestId? = nil
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "prompts/get"
    getter params : GetPromptRequestParams

    def initialize(@params : GetPromptRequestParams)
    end
  end
end
