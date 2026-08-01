module MCProtocol
  module Errors
    # The method does not exist or is not available.
    #
    # Standard JSON-RPC; named in the MCP schema from 2026-07-28.
    class MethodNotFoundError
      include JSON::Serializable

      CODE = -32601

      getter code : Int32 = CODE
      getter message : String
      getter data : JSON::Any?

      def initialize(@message : String, @data : JSON::Any? = nil, @code : Int32 = CODE)
      end
    end
  end
end
