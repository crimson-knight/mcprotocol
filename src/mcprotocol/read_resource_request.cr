module MCProtocol
  class ReadResourceRequestParams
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
    # The URI of the resource to read. The URI can use any protocol; it is up to the server how to interpret it.
    @[JSON::Field(converter: MCProtocol::URIConverter)]
    getter uri : URI

    def initialize(@uri : URI, @meta : RequestMetadata? = nil)
    end
  end

  # Sent from the client to the server, to read a specific resource URI.
  class ReadResourceRequest
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    property id : RequestId? = nil
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "resources/read"
    getter params : ReadResourceRequestParams

    def initialize(@params : ReadResourceRequestParams)
    end
  end
end
