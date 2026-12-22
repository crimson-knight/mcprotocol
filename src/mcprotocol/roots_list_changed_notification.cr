module MCProtocol
  # A notification from the client to the server, informing it that the list of roots has changed.
  # This notification should be sent whenever the client adds, removes, or modifies any root.
  # The server should then request an updated list of roots using the ListRootsRequest.
  class RootsListChangedNotification
    include JSON::Serializable
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "notifications/roots/list_changed"
    getter params : NotificationParams?

    def initialize(@params : NotificationParams? = nil)
    end
  end
end
