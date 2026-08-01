module MCProtocol
  # The typed JSON-RPC success envelope for a `completion/complete` response.
  #
  # Introduced in MCP protocol version 2026-07-28, which names a concrete response
  # type per method so a stateless server knows exactly what to emit.
  class CompleteResultResponse
    include JSON::Serializable

    getter id : RequestId
    getter jsonrpc : String = "2.0"
    getter result : CompleteResult

    def initialize(@id : RequestId, @result : CompleteResult, @jsonrpc : String = "2.0")
    end
  end
end
