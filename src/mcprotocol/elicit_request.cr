require "json"
require "./primitive_schema_definition"

module MCProtocol
  # Parameters for an elicitation request
  class ElicitRequestParams
    include JSON::Serializable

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
    getter type : String = "object"

    # Properties mapping field names to their schema definitions
    @[JSON::Field(key: "properties")]
    getter properties : Hash(String, PrimitiveSchemaDefinition)

    # Optional array of required field names
    @[JSON::Field(key: "required")]
    getter required : Array(String)?

    def initialize(@properties : Hash(String, PrimitiveSchemaDefinition), @required : Array(String)? = nil)
    end
  end

  # A request from the server to elicit additional information from the user via the client.
  class ElicitRequest
    include JSON::Serializable

    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    property id : RequestId? = nil
    property jsonrpc : String = "2.0"

    # The method name for elicitation requests
    @[JSON::Field(key: "method")]
    getter method : String = "elicitation/create"

    # The elicitation parameters
    @[JSON::Field(key: "params")]
    getter params : ElicitRequestParams

    def initialize(@params : ElicitRequestParams)
    end

    # Guards union dispatch inside the `InputRequest` union, whose sibling
    # `ListRootsRequest` has no required fields and would otherwise match this.
    def after_initialize
      unless @method == "elicitation/create"
        raise JSON::SerializableError.new("expected method \"elicitation/create\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
