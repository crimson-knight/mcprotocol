module MCProtocol
  # Identifies the URL interaction that finished.
  class ElicitationCompleteNotificationParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : Hash(String, JSON::Any)?

    # The `ElicitRequestURLParams#elicitationId` that has now completed.
    getter elicitationId : String

    # Identifies the completed URL interaction.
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

    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String
    getter method : String
    getter params : ElicitationCompleteNotificationParams

    # Reports completion of the URL interaction.
    def initialize(@params : ElicitationCompleteNotificationParams, @jsonrpc : String = "2.0")
      @method = "notifications/elicitation/complete"
    end

    # Checks the method discriminator before accepting the message.
    def after_initialize : Nil
      unless @method == "notifications/elicitation/complete"
        raise JSON::SerializableError.new("expected method \"notifications/elicitation/complete\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
