require "json"

module MCProtocol
  # Number schema definition for elicitation form validation.
  # Supports both integer and number types.
  class NumberSchema
    include JSON::Serializable

    # Default value for the field.
    #
    # Introduced in MCP protocol version 2025-11-25.
    property default : Float64? = nil

    # The schema type, can be "integer" or "number"
    @[JSON::Field(key: "type")]
    getter type : String

    # Optional description of the field
    @[JSON::Field(key: "description")]
    getter description : String?

    # Optional minimum value constraint
    @[JSON::Field(key: "minimum")]
    getter minimum : Float64?

    # Optional maximum value constraint
    @[JSON::Field(key: "maximum")]
    getter maximum : Float64?

    # Optional title for UI display
    @[JSON::Field(key: "title")]
    getter title : String?

    def initialize(@type : String, @description : String? = nil, @minimum : Float64? = nil, @maximum : Float64? = nil, @title : String? = nil)
      unless ["integer", "number"].includes?(@type)
        raise ArgumentError.new("NumberSchema type must be 'integer' or 'number'")
      end
    end

    # Checks the field type before union dispatch accepts this branch.
    def after_initialize : Nil
      unless @type == "number" || @type == "integer"
        raise JSON::SerializableError.new("expected number or integer, got #{@type.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
