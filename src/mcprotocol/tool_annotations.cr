module MCProtocol
  # Describes optional hints about a tool's effects and environment.
  struct ToolAnnotations
    include JSON::Serializable

    getter title : String?
    getter readOnlyHint : Bool?
    getter destructiveHint : Bool?
    getter idempotentHint : Bool?
    getter openWorldHint : Bool?

    # Records the hints supplied by the tool author.
    def initialize(@title : String? = nil, @readOnlyHint : Bool? = nil, @destructiveHint : Bool? = nil, @idempotentHint : Bool? = nil, @openWorldHint : Bool? = nil)
    end
  end
end
