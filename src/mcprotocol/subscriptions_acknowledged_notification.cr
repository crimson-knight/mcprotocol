module MCProtocol
  class SubscriptionsAcknowledgedNotificationParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : NotificationMetaObject?

    # The set of notifications the server actually subscribed the client to, which
    # may be narrower than what was requested.
    #
    # Introduced in 2026-07-28.
    getter notifications : SubscriptionFilter

    def initialize(@notifications : SubscriptionFilter, @meta : NotificationMetaObject? = nil)
    end
  end

  # Sent by the server on a `subscriptions/listen` stream to confirm which
  # notification types the client is now subscribed to.
  #
  # Introduced in MCP protocol version 2026-07-28.
  class SubscriptionsAcknowledgedNotification
    include JSON::Serializable

    getter jsonrpc : String = "2.0"
    getter method : String = "notifications/subscriptions/acknowledged"
    getter params : SubscriptionsAcknowledgedNotificationParams

    def initialize(@params : SubscriptionsAcknowledgedNotificationParams, @jsonrpc : String = "2.0")
    end
  end
end
