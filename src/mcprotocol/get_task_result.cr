module MCProtocol
  # The current state of a task, returned by `tasks/get`.
  #
  # Introduced in MCP protocol version 2025-11-25. The schema defines this as
  # `Result & Task`, so the task fields are inlined here rather than nested.
  class GetTaskResult
    include JSON::Serializable

    getter _meta : JSON::Any?
    getter taskId : String
    getter status : TaskStatus
    getter createdAt : String
    getter lastUpdatedAt : String
    @[JSON::Field(emit_null: true)]
    getter ttl : Int64?
    getter pollInterval : Int64?
    getter statusMessage : String?

    def initialize(@taskId : String, @status : TaskStatus, @createdAt : String, @lastUpdatedAt : String, @ttl : Int64? = nil, @pollInterval : Int64? = nil, @statusMessage : String? = nil, @_meta : JSON::Any? = nil)
    end
  end
end
