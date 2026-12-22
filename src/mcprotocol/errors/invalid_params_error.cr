module MCProtocol
  module Errors
    # Reports invalid method parameters. From 2026-07-28 this also covers 'resource not found', which moved here from -32002 to align with JSON-RPC.
    #
    # Standard JSON-RPC; named in the MCP schema from 2026-07-28.
    class InvalidParamsError
      include JSON::Serializable

      CODE = -32602

      getter code : Int32
      getter message : String
      getter data : JSON::Any?

      # Builds the invalid params error.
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
