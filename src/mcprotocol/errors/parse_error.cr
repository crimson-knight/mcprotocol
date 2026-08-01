module MCProtocol
  module Errors
    # Invalid JSON was received by the server.
    #
    # Standard JSON-RPC; named in the MCP schema from 2026-07-28.
    class ParseError
      include JSON::Serializable

      CODE = -32700

      getter code : Int32 = CODE
      getter message : String
      getter data : JSON::Any?

      def initialize(@message : String, @data : JSON::Any? = nil, @code : Int32 = CODE)
      end
    end
  end
end
