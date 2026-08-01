module MCProtocol
  class ResourceUpdatedNotificationParams
    include JSON::Serializable
    # The URI of the resource that has been updated. This might be a sub-resource of the one that the client actually subscribed to.
    @[JSON::Field(converter: MCProtocol::URIConverter)]
    getter uri : URI

    def initialize(@uri : URI)
    end
  end

  # A notification from the server to the client, informing it that a resource has changed and may need to be read again. This should only be sent if the client previously sent a resources/subscribe request.
  class ResourceUpdatedNotification
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    property id : RequestId? = nil
    property jsonrpc : String = "2.0"
    getter method : String = "notifications/resources/updated"
    getter params : ResourceUpdatedNotificationParams

    def initialize(@params : ResourceUpdatedNotificationParams)
    end
  end
end
