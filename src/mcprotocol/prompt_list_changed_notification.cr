module MCProtocol
  # An optional notification from the server to the client, informing it that the list of prompts it offers has changed. This may be issued by servers without any previous subscription from the client.
  class PromptListChangedNotification
    include JSON::Serializable
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "notifications/prompts/list_changed"
    getter params : NotificationParams?

    def initialize(@params : NotificationParams? = nil)
    end
  end
end
