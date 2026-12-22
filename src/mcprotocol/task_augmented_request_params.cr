module MCProtocol
  # Request params that may opt the request into task execution.
  #
  # Introduced in MCP protocol version 2025-11-25; removed from core in 2026-07-28.
  class TaskAugmentedRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : Hash(String, JSON::Any)?

    # Present when the client is asking for this request to be run as a task.
    #
    # Introduced in 2025-11-25.
    getter task : TaskMetadata?

    # Attaches optional task settings to a request.
    def initialize(@task : TaskMetadata? = nil, @meta : Hash(String, JSON::Any)? = nil)
    end
  end
end
