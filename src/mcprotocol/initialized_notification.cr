module MCProtocol
  # This notification is sent from the client to the server after initialization has finished.
  class InitializedNotification
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    property id : RequestId? = nil
    property jsonrpc : String = "2.0"
    getter method : String = "notifications/initialized"
    getter params : JSON::Any?

    def initialize(@params : JSON::Any? = nil)
    end
  end
end
