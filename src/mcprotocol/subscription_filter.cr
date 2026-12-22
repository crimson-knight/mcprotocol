module MCProtocol
  # Selects which server-to-client notifications a `subscriptions/listen` stream
  # should carry.
  #
  # Introduced in MCP protocol version 2026-07-28, which replaced the HTTP GET
  # endpoint and the `resources/subscribe` / `resources/unsubscribe` RPCs with a
  # single long-lived POST-response stream.
  struct SubscriptionFilter
    include JSON::Serializable

    # Subscribe to `notifications/tools/list_changed`.
    #
    # Introduced in 2026-07-28.
    getter toolsListChanged : Bool?

    # Subscribe to `notifications/prompts/list_changed`.
    #
    # Introduced in 2026-07-28.
    getter promptsListChanged : Bool?

    # Subscribe to `notifications/resources/list_changed`.
    #
    # Introduced in 2026-07-28.
    getter resourcesListChanged : Bool?

    # Subscribe to `notifications/resources/updated` for these specific resource
    # URIs. Replaces the removed `resources/subscribe` RPC.
    #
    # Introduced in 2026-07-28.
    getter resourceSubscriptions : Array(String)?

    # Selects change events and resource URIs.
    def initialize(@toolsListChanged : Bool? = nil, @promptsListChanged : Bool? = nil, @resourcesListChanged : Bool? = nil, @resourceSubscriptions : Array(String)? = nil)
    end
  end
end
