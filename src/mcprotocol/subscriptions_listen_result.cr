module MCProtocol
  # The server's acknowledgement that a `subscriptions/listen` stream is open.
  #
  # Introduced in MCP protocol version 2026-07-28. The subscription identifier the
  # server minted is carried in `_meta` and is echoed on every notification
  # delivered over the stream.
  class SubscriptionsListenResult
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : SubscriptionsListenResultMetaObject

    # Always `"complete"`. Required in 2026-07-28.
    getter resultType : String

    # Returns metadata for the new subscription.
    def initialize(@meta : SubscriptionsListenResultMetaObject, @resultType : String = ResultType::COMPLETE)
    end
  end
end
