require "./elicit_request"

module MCProtocol
  # Params for form-mode elicitation: the server asks the client to collect
  # structured data from the user against a restricted JSON Schema.
  #
  # Introduced in MCP protocol version 2025-11-25, when elicitation gained an
  # explicit `mode` discriminator so URL-mode could be added alongside it. This is
  # the same shape the shard already modelled as `ElicitRequestParams`, plus
  # `mode` and the task opt-in.
  class ElicitRequestFormParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : Hash(String, JSON::Any)?

    # The message to present to the user.
    getter message : String

    # A restricted subset of JSON Schema: only top-level properties, no nesting.
    @[JSON::Field(key: "requestedSchema")]
    getter requested_schema : ElicitRequestSchema

    # Always `"form"`. Optional in the schema, defaulted here.
    #
    # Introduced in 2025-11-25.
    getter mode : String = "form"

    # Present when the client asked for this elicitation to run as a task.
    #
    # Introduced in 2025-11-25; removed from core in 2026-07-28.
    getter task : TaskMetadata?

    def initialize(@message : String, @requested_schema : ElicitRequestSchema, @mode : String = "form", @task : TaskMetadata? = nil, @meta : Hash(String, JSON::Any)? = nil)
    end

    # Validates the discriminator on decoded messages.
    def after_initialize : Nil
      unless @mode == "form"
        raise JSON::SerializableError.new("expected mode \"form\", got #{@mode.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
