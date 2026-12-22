module MCProtocol
  class ListToolsRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    property meta : RequestMetadata? = nil

    # An opaque token representing the current pagination position.
    # If provided, the server should return results starting after this cursor.
    getter cursor : String?

    def initialize(@cursor : String? = nil, @meta : RequestMetadata? = nil)
    end
  end

  # Sent from the client to request a list of tools the server has.
  class ListToolsRequest
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    property id : RequestId? = nil
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "tools/list"
    getter params : ListToolsRequestParams?

    def initialize(@params : ListToolsRequestParams? = nil)
    end
  end
end
