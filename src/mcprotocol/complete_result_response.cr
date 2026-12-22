module MCProtocol
  # Wraps a successful `completion/complete` response.
  #
  # Introduced in MCP protocol version 2026-07-28, which names a concrete response
  # type per method so a stateless server knows exactly what to emit.
  class CompleteResultResponse
    include JSON::Serializable

    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter result : CompleteResult

    # Builds the response for the given request ID.
    def initialize(@id : RequestId, @result : CompleteResult, @jsonrpc : String = "2.0")
    end
  end
end
