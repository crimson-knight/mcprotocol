module MCProtocol
  # Represents a successful JSON-RPC response.
  #
  # Introduced as a named type in MCP protocol version 2025-11-25, when
  # `JSONRPCResponse` was split into a success arm and an error arm. The existing
  # `JSONRPCResponse` class models the same shape and is retained unchanged.
  class JSONRPCResultResponse
    include JSON::Serializable

    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter result : Result

    # Builds the response for the given request ID.
    def initialize(@id : RequestId, @result : Result, @jsonrpc : String = "2.0")
    end
  end
end
