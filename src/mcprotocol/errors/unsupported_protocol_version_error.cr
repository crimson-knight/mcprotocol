module MCProtocol
  module Errors
    # The client requested a protocol version the server does not support.
    #
    # Introduced in MCP protocol version 2026-07-28, replacing the version check that used to happen during the removed `initialize` handshake. Renumbered from -32004 to -32022.
    #
    # NOTE: this is the JSON-RPC error *response* payload. The raisable Crystal
    # exception of a similar name, where one exists, lives directly under
    # `MCProtocol`.
    class UnsupportedProtocolVersionError
      include JSON::Serializable

      CODE = -32022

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
