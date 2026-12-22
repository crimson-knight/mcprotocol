module MCProtocol
  # The payload of a completed task. The concrete shape is that of whatever
  # result the original request would have produced, so extra keys are preserved
  # rather than dropped.
  #
  # Introduced in MCP protocol version 2025-11-25; removed in 2026-07-28.
  class GetTaskPayloadResult
    include JSON::Serializable
    include JSON::Serializable::Unmapped

    @[JSON::Field(key: "_meta")]
    getter meta : MetaObject?

    # Attaches optional metadata to the original result.
    def initialize(@meta : MetaObject? = nil)
    end
  end
end
