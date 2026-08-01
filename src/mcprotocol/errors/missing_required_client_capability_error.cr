module MCProtocol
  module Errors
    # The server needs a client capability that the request's `_meta` did not declare.
    #
    # Introduced in MCP protocol version 2026-07-28, where capabilities are declared per-request rather than once at initialization. Renumbered from -32003 to -32021.
    #
    # NOTE: this is the JSON-RPC error *response* payload. The raisable Crystal
    # exception of a similar name, where one exists, lives directly under
    # `MCProtocol`.
    class MissingRequiredClientCapabilityError
      include JSON::Serializable

      CODE = -32021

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
