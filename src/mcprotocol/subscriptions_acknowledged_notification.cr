module MCProtocol
  # Lists the notifications enabled by the server.
  class SubscriptionsAcknowledgedNotificationParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : NotificationMetaObject?

    # The set of notifications the server actually subscribed the client to, which
    # may be narrower than what was requested.
    #
    # Introduced in 2026-07-28.
    getter notifications : SubscriptionFilter

    # Records the accepted notification filter.
    def initialize(@notifications : SubscriptionFilter, @meta : NotificationMetaObject? = nil)
    end
  end

  # Sent by the server on a `subscriptions/listen` stream to confirm which
  # notification types the client is now subscribed to.
  #
  # Introduced in MCP protocol version 2026-07-28.
  class SubscriptionsAcknowledgedNotification
    include JSON::Serializable

    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter method : String
    getter params : SubscriptionsAcknowledgedNotificationParams

    # Confirms the filter in effect on the stream.
    def initialize(@params : SubscriptionsAcknowledgedNotificationParams, @jsonrpc : String = "2.0")
      @method = "notifications/subscriptions/acknowledged"
    end

    # Checks the method discriminator before accepting the message.
    def after_initialize : Nil
      unless @method == "notifications/subscriptions/acknowledged"
        raise JSON::SerializableError.new("expected method \"notifications/subscriptions/acknowledged\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
