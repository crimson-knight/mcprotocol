module MCProtocol
  # Selects the notifications the client wants to receive.
  class SubscriptionsListenRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    property meta : RequestMetadata?

    # Which server-to-client notifications this stream should carry. Required.
    #
    # Introduced in 2026-07-28.
    getter notifications : SubscriptionFilter

    # Specifies which notifications the client wants.
    def initialize(@notifications : SubscriptionFilter, @meta : RequestMetadata? = nil)
    end
  end

  # Opens a long-lived channel for notifications that are not scoped to a
  # specific request.
  #
  # Introduced in MCP protocol version 2026-07-28, replacing both the HTTP GET
  # endpoint and the removed `resources/subscribe` / `resources/unsubscribe` RPCs,
  # so HTTP and STDIO behave identically. Request-scoped notifications such as
  # `notifications/progress` and `notifications/message` continue to flow on the
  # response stream of the request they relate to, not on this stream.
  class SubscriptionsListenRequest
    include JSON::Serializable

    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter method : String
    getter params : SubscriptionsListenRequestParams

    # Opens a notification stream for the supplied filter.
    def initialize(@params : SubscriptionsListenRequestParams, @id : RequestId, @jsonrpc : String = "2.0")
      @method = "subscriptions/listen"
    end

    # Validates the discriminator on decoded messages.
    def after_initialize : Nil
      unless @method == "subscriptions/listen"
        raise JSON::SerializableError.new("expected method \"subscriptions/listen\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
