require "json"

module MCProtocol
  # String schema definition for elicitation form validation.
  # Supports format validation for date, date-time, email, uri.
  class StringSchema
    include JSON::Serializable
    include JSON::Serializable::Unmapped

    # Default value for the field.
    #
    # Introduced in MCP protocol version 2025-11-25.
    property default : String? = nil

    # The schema type, always "string"
    @[JSON::Field(key: "type")]
    getter type : String

    # Optional description of the field
    @[JSON::Field(key: "description")]
    getter description : String?

    # Optional format validation: date, date-time, email, uri
    @[JSON::Field(key: "format")]
    getter format : String?

    # Optional minimum length constraint
    @[JSON::Field(key: "minLength")]
    getter min_length : UInt64?

    # Optional maximum length constraint
    @[JSON::Field(key: "maxLength")]
    getter max_length : UInt64?

    # Optional title for UI display
    @[JSON::Field(key: "title")]
    getter title : String?

    def initialize(@description : String? = nil, @format : String? = nil, @min_length : UInt64? = nil, @max_length : UInt64? = nil, @title : String? = nil)
      @type = "string"
      if @format && !["date", "date-time", "email", "uri"].includes?(@format)
        raise ArgumentError.new("StringSchema format must be one of: date, date-time, email, uri")
      end
    end

    # Checks the field type before union dispatch accepts this branch.
    def after_initialize : Nil
      unless @type == "string"
        raise JSON::SerializableError.new("expected type \"string\", got #{@type.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
      if json_unmapped.has_key?("enum") || json_unmapped.has_key?("oneOf")
        raise JSON::SerializableError.new("expected a plain string schema", self.class.to_s, nil, 0, 0, nil)
      end
      if @format && !{"date", "date-time", "email", "uri"}.includes?(@format)
        raise JSON::SerializableError.new("invalid format: #{@format.inspect}", self.class.to_s, "format", 0, 0, nil)
      end
    end
  end
end
