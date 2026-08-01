module MCProtocol
  # An error JSON-RPC response.
  #
  # Introduced as a named type in MCP protocol version 2025-11-25, when
  # `JSONRPCResponse` was split into a success arm and an error arm. Unlike
  # `JSONRPCError`, `id` is nullable here: a parse error can occur before any
  # request id is known.
  class JSONRPCErrorResponse
    include JSON::Serializable

    getter error : Error
    getter id : RequestId?
    getter jsonrpc : String = "2.0"

    def initialize(@error : Error, @id : RequestId? = nil, @jsonrpc : String = "2.0")
    end
  end
end
