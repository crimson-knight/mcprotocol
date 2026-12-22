module MCProtocol
  # This notification is sent from the client to the server after initialization has finished.
  class InitializedNotification
    include JSON::Serializable
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "notifications/initialized"
    getter params : NotificationParams?

    def initialize(@params : NotificationParams? = nil)
    end
  end
end
