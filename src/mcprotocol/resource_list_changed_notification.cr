module MCProtocol
  # An optional notification from the server to the client, informing it that the list of resources it can read from has changed. This may be issued by servers without any previous subscription from the client.
  class ResourceListChangedNotification
    include JSON::Serializable
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "notifications/resources/list_changed"
    getter params : NotificationParams?

    def initialize(@params : NotificationParams? = nil)
    end
  end
end
