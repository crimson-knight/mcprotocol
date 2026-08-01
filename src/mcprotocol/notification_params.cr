module MCProtocol
  # Common params carried by any notification.
  #
  # Introduced as a named type in MCP protocol version 2025-11-25. In 2026-07-28
  # `_meta` is typed as `NotificationMetaObject`, which carries the
  # `io.modelcontextprotocol/subscriptionId` tag identifying the
  # `subscriptions/listen` stream a notification belongs to.
  class NotificationParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : NotificationMetaObject?

    def initialize(@meta : NotificationMetaObject? = nil)
    end
  end
end
