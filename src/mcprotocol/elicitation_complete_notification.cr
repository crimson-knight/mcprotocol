module MCProtocol
  class ElicitationCompleteNotificationParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : Hash(String, JSON::Any)?

    # The `ElicitRequestURLParams#elicitationId` that has now completed.
    getter elicitationId : String

    def initialize(@elicitationId : String, @meta : Hash(String, JSON::Any)? = nil)
    end
  end

  # Tells the client that an out-of-band URL elicitation has finished.
  #
  # Introduced in MCP protocol version 2025-11-25 and REMOVED in 2026-07-28: a
  # server-initiated completion signal no longer fits the protocol now that the
  # client discovers the outcome by retrying the original request.
  class ElicitationCompleteNotification
    include JSON::Serializable

    getter jsonrpc : String = "2.0"
    getter method : String = "notifications/elicitation/complete"
    getter params : ElicitationCompleteNotificationParams

    def initialize(@params : ElicitationCompleteNotificationParams, @jsonrpc : String = "2.0")
    end
  end
end
