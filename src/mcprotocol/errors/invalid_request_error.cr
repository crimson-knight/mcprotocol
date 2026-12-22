module MCProtocol
  module Errors
    # The JSON sent is not a valid Request object.
    #
    # Standard JSON-RPC; named in the MCP schema from 2026-07-28.
    class InvalidRequestError
      include JSON::Serializable

      CODE = -32600

      getter code : Int32
      getter message : String
      getter data : JSON::Any?

      # Builds the invalid request error.
      def initialize(@message : String, @data : JSON::Any? = nil, @code : Int32 = CODE)
        after_initialize
      end

      # Checks this error's assigned JSON-RPC code.
      def after_initialize : Nil
        unless @code == CODE
          raise JSON::SerializableError.new("expected code #{CODE}, got #{@code}", self.class.to_s, "code", 0, 0, nil)
        end
      end
    end
  end
end
