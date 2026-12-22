require "./input_required_result"

module MCProtocol
  # The typed JSON-RPC success envelope for a `prompts/get` response.
  #
  # Introduced in MCP protocol version 2026-07-28, which names a concrete response
  # type per method so a stateless server knows exactly what to emit. Because this method can require more input, the result is either the
  # normal result or an `InputRequiredResult` (MRTR).
  class GetPromptResultResponse
    include JSON::Serializable

    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter result : InputRequiredResult | GetPromptResult

    def initialize(@id : RequestId, @result : InputRequiredResult | GetPromptResult, @jsonrpc : String = "2.0")
    end
  end
end
