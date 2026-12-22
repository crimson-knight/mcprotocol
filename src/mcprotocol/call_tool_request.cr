module MCProtocol
  class CallToolRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    property meta : RequestMetadata? = nil

    # Present when the client is asking for this request to run as a task.
    #
    # Introduced in MCP protocol version 2025-11-25; removed from core in 2026-07-28.
    property task : TaskMetadata? = nil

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
    getter arguments : JSON::Any?
    getter name : String

    def initialize(@name : String, @arguments : JSON::Any? = nil, @meta : RequestMetadata? = nil)
    end
  end

  # Used by the client to invoke a tool provided by the server.
  class CallToolRequest
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    property id : RequestId? = nil
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "tools/call"
    getter params : CallToolRequestParams

    def initialize(@params : CallToolRequestParams)
    end
  end
end
