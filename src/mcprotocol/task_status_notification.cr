module MCProtocol
  # Params of a task status notification: the notification envelope merged with
  # the task's current state.
  #
  # Introduced in MCP protocol version 2025-11-25.
  class TaskStatusNotificationParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : Hash(String, JSON::Any)?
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

    # Records a task state change.
    def initialize(@taskId : String, @status : TaskStatus, @createdAt : String, @lastUpdatedAt : String, @ttl : UInt64? = nil, @pollInterval : UInt64? = nil, @statusMessage : String? = nil, @meta : Hash(String, JSON::Any)? = nil)
      @ttl_present = true
    end

    # Distinguishes an explicitly null lifetime from a missing required key.
    def after_initialize : Nil
      unless @ttl_present
        raise JSON::SerializableError.new("Missing JSON attribute: ttl", self.class.to_s, "ttl", 0, 0, nil)
      end
    end
  end

  # Sent by the server when a task changes state.
  #
  # Introduced in MCP protocol version 2025-11-25; removed from core in 2026-07-28.
  class TaskStatusNotification
    include JSON::Serializable

    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter method : String
    getter params : TaskStatusNotificationParams

    # Notifies the peer of the new task state.
    def initialize(@params : TaskStatusNotificationParams, @jsonrpc : String = "2.0")
      @method = "notifications/tasks/status"
    end

    # Checks the method discriminator before accepting the message.
    def after_initialize : Nil
      unless @method == "notifications/tasks/status"
        raise JSON::SerializableError.new("expected method \"notifications/tasks/status\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
