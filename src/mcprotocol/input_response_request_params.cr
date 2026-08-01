module MCProtocol
  # The params shape a client uses when retrying a request that previously
  # returned an `InputRequiredResult`.
  #
  # Introduced in MCP protocol version 2026-07-28. Concrete request params
  # (`CallToolRequestParams`, `GetPromptRequestParams`, `ReadResourceRequestParams`)
  # gained the same `inputResponses` / `requestState` pair.
  class InputResponseRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : RequestMetaObject?

    # The client's answers, keyed exactly as the server keyed `inputRequests`.
    #
    # Introduced in 2026-07-28.
    getter inputResponses : InputResponses?

    # The opaque state the server returned alongside its `inputRequests`.
    #
    # Introduced in 2026-07-28.
    getter requestState : String?

    def initialize(@meta : RequestMetaObject? = nil, @inputResponses : InputResponses? = nil, @requestState : String? = nil)
    end
  end
end
