require "json"

module MCProtocol
  # Enum schema definition for elicitation form validation.
  # Provides a list of allowable string values with optional display names.
  class EnumSchema
    include JSON::Serializable

    # Default value for the field.
    #
    # Introduced in MCP protocol version 2025-11-25.
    property default : String? = nil

    # The schema type, always "string" for enums
    @[JSON::Field(key: "type")]
    getter type : String

    # Required array of enumerated values
    @[JSON::Field(key: "enum")]
    getter enum : Array(String)

    # Optional array of human-readable names corresponding to enum values
    @[JSON::Field(key: "enumNames")]
    getter enum_names : Array(String)?

    # Optional description of the field
    @[JSON::Field(key: "description")]
    getter description : String?

    # Optional title for UI display
    @[JSON::Field(key: "title")]
    getter title : String?

    def initialize(@enum : Array(String), @enum_names : Array(String)? = nil, @description : String? = nil, @title : String? = nil)
      @type = "string"
      names = @enum_names
      if names && names.size != @enum.size
        raise ArgumentError.new("EnumSchema enumNames array must match the size of enum array")
      end
    end

    # Checks the field type before union dispatch accepts this branch.
    def after_initialize : Nil
      unless @type == "string"
        raise JSON::SerializableError.new("expected type \"string\", got #{@type.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end

module MCProtocol
  # Pairs a wire value with the display label for a form option.
  struct EnumOption
    include JSON::Serializable

    @[JSON::Field(key: "const")]
    getter value : String
    getter title : String

    # Names one selectable value.
    def initialize(@value : String, @title : String)
    end
  end

  # Offers labeled alternatives for a single selection.
  struct TitledSingleSelectEnumSchema
    include JSON::Serializable

    getter type : String
    getter oneOf : Array(EnumOption)
    getter default : String?
    getter title : String?
    getter description : String?

    # Describes a single-choice string.
    def initialize(@oneOf : Array(EnumOption), @default : String? = nil, @title : String? = nil, @description : String? = nil)
      @type = "string"
    end

    # Checks the single selection discriminator.
    def after_initialize : Nil
      unless @type == "string"
        raise JSON::SerializableError.new("expected type \"string\", got #{@type.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end

  # Lists the labeled items available in a multiple selection.
  struct TitledEnumItems
    include JSON::Serializable

    getter anyOf : Array(EnumOption)

    # Groups the available options.
    def initialize(@anyOf : Array(EnumOption))
    end
  end

  # Describes an array of choices with or without display labels.
  struct MultiSelectEnumSchema
    include JSON::Serializable

    getter type : String
    getter items : EnumSchema | TitledEnumItems
    getter default : Array(String)?
    getter minItems : UInt64?
    getter maxItems : UInt64?
    getter title : String?
    getter description : String?

    # Collects the options and optional selection limits.
    def initialize(@items : EnumSchema | TitledEnumItems, @default : Array(String)? = nil, @minItems : UInt64? = nil, @maxItems : UInt64? = nil, @title : String? = nil, @description : String? = nil)
      @type = "array"
    end

    # Checks the multiple selection discriminator.
    def after_initialize : Nil
      unless @type == "array"
        raise JSON::SerializableError.new("expected type \"array\", got #{@type.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
