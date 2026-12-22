module MCProtocol
  # Represents a failed JSON-RPC request.
  #
  # Introduced as a named type in MCP protocol version 2025-11-25, when
  # `JSONRPCResponse` was split into a success arm and an error arm. Unlike
  # `JSONRPCError`, `id` is nullable here: a parse error can occur before any
  # request id is known.
  class JSONRPCErrorResponse
    include JSON::Serializable

    getter error : Error
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId?
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String

    # Associates the error with an optional request ID.
    def initialize(@error : Error, @id : RequestId? = nil, @jsonrpc : String = "2.0")
    end
  end
end
