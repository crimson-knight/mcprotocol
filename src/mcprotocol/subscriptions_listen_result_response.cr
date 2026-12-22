module MCProtocol
  # The typed JSON-RPC success envelope for a `subscriptions/listen` response.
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

    def initialize(@id : RequestId, @result : SubscriptionsListenResult, @jsonrpc : String = "2.0")
    end
  end
end
