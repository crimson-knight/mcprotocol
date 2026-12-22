module MCProtocol
  class SetLevelRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    property meta : LegacyRequestMetaObject? = nil
    # The level of logging that the client wants to receive from the server. The server should send all logs at this level and higher (i.e., more severe) to the client as notifications/message.
    getter level : LoggingLevel

    def initialize(@level : LoggingLevel)
    end
  end

  # A request from the client to the server, to enable or adjust logging.
  class SetLevelRequest
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    property id : RequestId? = nil
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "logging/setLevel"
    getter params : SetLevelRequestParams

    def initialize(@params : SetLevelRequestParams)
    end
  end
end
