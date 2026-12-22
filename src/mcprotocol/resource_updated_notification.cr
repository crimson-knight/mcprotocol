module MCProtocol
  class ResourceUpdatedNotificationParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    property meta : NotificationMetaObject? = nil
    # The URI of the resource that has been updated. This might be a sub-resource of the one that the client actually subscribed to.
    @[JSON::Field(converter: MCProtocol::URIConverter)]
    getter uri : URI

    def initialize(@uri : URI)
    end
  end

  # A notification from the server to the client, informing it that a resource has changed and may need to be read again. This should only be sent if the client previously sent a resources/subscribe request.
  class ResourceUpdatedNotification
    include JSON::Serializable
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String = "notifications/resources/updated"
    getter params : ResourceUpdatedNotificationParams

    def initialize(@params : ResourceUpdatedNotificationParams)
    end
  end
end
