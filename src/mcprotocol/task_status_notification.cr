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
    @[JSON::Field(emit_null: true)]
    getter ttl : Int64?
    getter pollInterval : Int64?
    getter statusMessage : String?

    def initialize(@taskId : String, @status : TaskStatus, @createdAt : String, @lastUpdatedAt : String, @ttl : Int64? = nil, @pollInterval : Int64? = nil, @statusMessage : String? = nil, @meta : Hash(String, JSON::Any)? = nil)
    end
  end

  # Sent by the server when a task changes state.
  #
  # Introduced in MCP protocol version 2025-11-25; removed from core in 2026-07-28.
  class TaskStatusNotification
    include JSON::Serializable

    getter jsonrpc : String = "2.0"
    getter method : String = "notifications/tasks/status"
    getter params : TaskStatusNotificationParams

    def initialize(@params : TaskStatusNotificationParams, @jsonrpc : String = "2.0")
    end
  end
end
