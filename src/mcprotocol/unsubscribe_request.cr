module MCProtocol
  class UnsubscribeRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    property meta : LegacyRequestMetaObject? = nil
    # The URI of the resource to unsubscribe from.
    @[JSON::Field(converter: MCProtocol::URIConverter)]
    getter uri : URI

    def initialize(@uri : URI)
    end
  end

  # Sent from the client to request cancellation of resources/updated notifications from the server. This should follow a previous resources/subscribe request.
  class UnsubscribeRequest
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    property id : RequestId? = nil
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "resources/unsubscribe"
    getter params : UnsubscribeRequestParams

    def initialize(@params : UnsubscribeRequestParams)
    end
  end
end
