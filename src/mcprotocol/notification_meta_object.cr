module MCProtocol
  # Carries the `_meta` envelope carried by 2026-07-28 notifications delivered on a
  # `subscriptions/listen` stream.
  #
  # Introduced in MCP protocol version 2026-07-28.
  class NotificationMetaObject
    include JSON::Serializable
    include JSON::Serializable::Unmapped

    # Tags the notification with the subscription that produced it, so a client
    # multiplexing several listen streams can route it.
    #
    # Introduced in 2026-07-28.
    @[JSON::Field(key: "io.modelcontextprotocol/subscriptionId", converter: MCProtocol::RequestIdConverter)]
    getter subscription_id : RequestId?

    # Identifies the subscription that produced this notification.
    def initialize(@subscription_id : RequestId? = nil)
    end
  end
end
