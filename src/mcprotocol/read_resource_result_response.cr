require "./input_required_result"

module MCProtocol
  # Wraps a successful `resources/read` response.
  #
  # Introduced in MCP protocol version 2026-07-28, which names a concrete response
  # type per method so a stateless server knows exactly what to emit. Because this method can require more input, the result is either the
  # normal result or an `InputRequiredResult` (MRTR).
  class ReadResourceResultResponse
    include JSON::Serializable

    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter result : InputRequiredResult | ReadResourceResult

    # Builds the response for the given request ID.
    def initialize(@id : RequestId, @result : InputRequiredResult | ReadResourceResult, @jsonrpc : String = "2.0")
    end
  end
end
