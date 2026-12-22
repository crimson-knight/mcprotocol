module MCProtocol
  # Carries the `_meta` envelope of a `subscriptions/listen` result, which MUST carry the
  # subscription identifier the server minted for the stream.
  #
  # Introduced in MCP protocol version 2026-07-28.
  class SubscriptionsListenResultMetaObject
    include JSON::Serializable
    include JSON::Serializable::Unmapped

    # The identifier the server assigned to this subscription. Required.
    #
    # Introduced in 2026-07-28.
    @[JSON::Field(key: "io.modelcontextprotocol/subscriptionId", converter: MCProtocol::RequestIdConverter)]
    getter subscription_id : RequestId

    # Identifies the server software.
    #
    # Introduced in 2026-07-28.
    @[JSON::Field(key: "io.modelcontextprotocol/serverInfo")]
    getter server_info : Implementation?

    # Identifies the new subscription and optional server.
    def initialize(@subscription_id : RequestId, @server_info : Implementation? = nil)
    end
  end
end
