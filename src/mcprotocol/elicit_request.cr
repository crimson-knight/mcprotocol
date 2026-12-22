require "json"
require "./primitive_schema_definition"
require "./elicit_request_form_params"
require "./elicit_request_url_params"

module MCProtocol
  # Parameters for an elicitation request
  class ElicitRequestParams
    include JSON::Serializable

    include JSON::Serializable::Unmapped

    # The message to present to the user
    @[JSON::Field(key: "message")]
    getter message : String

    # A restricted subset of JSON Schema - only top-level properties are allowed, without nesting
    @[JSON::Field(key: "requestedSchema")]
    getter requested_schema : ElicitRequestSchema

    def initialize(@message : String, @requested_schema : ElicitRequestSchema)
    end
  end

  # The restricted JSON Schema for elicitation requests
  class ElicitRequestSchema
    include JSON::Serializable

    # The schema type, always "object"
    @[JSON::Field(key: "type")]
    getter type : String

    # Properties mapping field names to their schema definitions
    @[JSON::Field(key: "properties")]
    getter properties : Hash(String, PrimitiveSchemaDefinition)

    # Optional array of required field names
    @[JSON::Field(key: "required")]
    getter required : Array(String)?

    def initialize(@properties : Hash(String, PrimitiveSchemaDefinition), @required : Array(String)? = nil)
      @type = "object"
    end

    # Checks the field type before union dispatch accepts this branch.
    def after_initialize : Nil
      unless @type == "object"
        raise JSON::SerializableError.new("expected type \"object\", got #{@type.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end

  # Describes the parameters accepted across all three elicitation revisions.
  alias ElicitParams = ElicitRequestURLParams | ElicitRequestFormParams | ElicitRequestParams

  # Selects the parameter type before deserializing so the legacy form cannot
  # absorb an invalid mode as an unknown field.
  struct ElicitParamsConverter
    include JSON::Serializable

    @[JSON::Field(presence: true)]
    getter mode : String?
    @[JSON::Field(ignore: true)]
    getter? mode_present : Bool = false

    # Reads the branch selected by the optional mode.
    def self.from_json(parser : JSON::PullParser) : ElicitParams
      raw = parser.read_raw
      tag = from_json(raw)
      return ElicitRequestParams.from_json(raw) unless tag.mode_present?
      case tag.mode
      when "url"  then ElicitRequestURLParams.from_json(raw)
      when "form" then ElicitRequestFormParams.from_json(raw)
      else
        raise JSON::SerializableError.new("expected mode \"url\" or \"form\", got #{tag.mode.inspect}", self.to_s, "mode", 0, 0, nil)
      end
    end

    # Writes the selected parameter type unchanged.
    def self.to_json(value : ElicitParams, builder : JSON::Builder) : Nil
      value.to_json(builder)
    end
  end

  # A request from the server to elicit additional information from the user via the client.
  class ElicitRequest
    include JSON::Serializable

    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    property id : RequestId? = nil
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String?

    # The method name for elicitation requests
    @[JSON::Field(key: "method")]
    getter method : String

    # The elicitation parameters
    @[JSON::Field(key: "params", converter: MCProtocol::ElicitParamsConverter)]
    getter params : ElicitParams

    def initialize(@params : ElicitParams)
      @method = "elicitation/create"
    end

    # Guards union dispatch inside the `InputRequest` union, whose sibling
    # `ListRootsRequest` has no required fields and would otherwise match this.
    # Validates the discriminator on decoded messages.
    def after_initialize : Nil
      unless @method == "elicitation/create"
        raise JSON::SerializableError.new("expected method \"elicitation/create\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
