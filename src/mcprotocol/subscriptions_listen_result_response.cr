module MCProtocol
  # Wraps a successful `subscriptions/listen` response.
  #
  # Introduced in MCP protocol version 2026-07-28, which names a concrete response
  # type per method so a stateless server knows exactly what to emit.
  class SubscriptionsListenResultResponse
    include JSON::Serializable

    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter result : SubscriptionsListenResult

    # Builds the response for the given request ID.
    def initialize(@id : RequestId, @result : SubscriptionsListenResult, @jsonrpc : String = "2.0")
    end
  end
end
