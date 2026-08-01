module MCProtocol
  # An optional notification from the server to the client, informing it that the list of resources it can read from has changed. This may be issued by servers without any previous subscription from the client.
  class ResourceListChangedNotification
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    property id : RequestId? = nil
    property jsonrpc : String = "2.0"
    getter method : String = "notifications/resources/list_changed"
    getter params : JSON::Any?

    def initialize(@params : JSON::Any? = nil)
    end
  end
end
