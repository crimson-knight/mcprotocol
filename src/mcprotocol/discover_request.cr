module MCProtocol
  # Asks the server to advertise its supported protocol versions,
  # capabilities and identity.
  #
  # Introduced in MCP protocol version 2026-07-28. Servers **MUST** implement
  # `server/discover`. Clients **MAY** call it for up-front version selection, or
  # as a backward-compatibility probe on STDIO, but are not required to: version
  # negotiation can also happen inline via per-request `_meta`.
  class DiscoverRequest
    include JSON::Serializable

    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter method : String
    getter params : RequestParams

    # Requests server capabilities for this client.
    def initialize(@params : RequestParams, @id : RequestId, @jsonrpc : String = "2.0")
      @method = "server/discover"
    end

    # Guards union dispatch: without this, a `server/discover` payload could be
    # decoded as a different all-optional request type.
    # Validates the discriminator on decoded messages.
    def after_initialize : Nil
      unless @method == "server/discover"
        raise JSON::SerializableError.new("expected method \"server/discover\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
