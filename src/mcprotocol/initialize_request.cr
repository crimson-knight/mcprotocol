module MCProtocol
  class InitializeRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    property meta : LegacyRequestMetaObject? = nil
    getter capabilities : ClientCapabilities
    getter clientInfo : Implementation
    # The latest version of the Model Context Protocol that the client supports. The client MAY decide to support older versions as well.
    getter protocolVersion : String

    def initialize(@capabilities : ClientCapabilities, @clientInfo : Implementation, @protocolVersion : String)
    end
  end

  # This request is sent from the client to the server when it first connects, asking it to begin initialization.
  class InitializeRequest
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    property id : RequestId? = nil
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "initialize"
    getter params : InitializeRequestParams

    def initialize(@params : InitializeRequestParams)
    end
  end
end
