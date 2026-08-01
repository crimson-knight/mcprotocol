module MCProtocol
  # A notification from the client to the server, informing it that the list of roots has changed.
  # This notification should be sent whenever the client adds, removes, or modifies any root.
  # The server should then request an updated list of roots using the ListRootsRequest.
  class RootsListChangedNotification
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    property id : RequestId? = nil
    property jsonrpc : String = "2.0"
    getter method : String = "notifications/roots/list_changed"
    getter params : JSON::Any?

    def initialize(@params : JSON::Any? = nil)
    end
  end
end
