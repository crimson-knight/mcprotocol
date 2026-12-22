module MCProtocol
  # Reports the current state of a task through `tasks/get`.
  #
  # Introduced in MCP protocol version 2025-11-25. The schema defines this as
  # `Result & Task`, so the task fields are inlined here rather than nested.
  class GetTaskResult
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : MetaObject?
    getter taskId : String
    getter status : TaskStatus
    getter createdAt : String
    getter lastUpdatedAt : String
    @[JSON::Field(ignore: true)]
    @ttl_present : Bool = false

    @[JSON::Field(emit_null: true, presence: true)]
    getter ttl : UInt64?
    getter pollInterval : UInt64?
    getter statusMessage : String?

    # Records the state returned by polling.
    def initialize(@taskId : String, @status : TaskStatus, @createdAt : String, @lastUpdatedAt : String, @ttl : UInt64? = nil, @pollInterval : UInt64? = nil, @statusMessage : String? = nil, @meta : MetaObject? = nil)
      @ttl_present = true
    end

    # Distinguishes an explicitly null lifetime from a missing required key.
    def after_initialize : Nil
      unless @ttl_present
        raise JSON::SerializableError.new("Missing JSON attribute: ttl", self.class.to_s, "ttl", 0, 0, nil)
      end
    end
  end
end
