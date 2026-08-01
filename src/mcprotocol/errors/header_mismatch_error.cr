module MCProtocol
  module Errors
    # The `MCP-Protocol-Version`, `Mcp-Method` or `Mcp-Name` HTTP header did not match the request body.
    #
    # Introduced in MCP protocol version 2026-07-28, which requires `Mcp-Method` and `Mcp-Name` headers on Streamable HTTP POSTs so gateways can route without parsing the body. Renumbered from -32001 to -32020 by the 2026-07-28 error-code allocation policy.
    #
    # NOTE: this is the JSON-RPC error *response* payload. The raisable Crystal
    # exception of a similar name, where one exists, lives directly under
    # `MCProtocol`.
    class HeaderMismatchError
      include JSON::Serializable

      CODE = -32020

      getter error : Error
      getter id : RequestId?
      getter jsonrpc : String = "2.0"

      def initialize(@error : Error, @id : RequestId? = nil, @jsonrpc : String = "2.0")
      end

      # Builds the response with this error class's allocated code.
      def self.build(message : String, id : RequestId? = nil, data : JSON::Any? = nil) : self
        new(Error.new(CODE.to_i64, message, data), id)
      end
    end
  end
end
