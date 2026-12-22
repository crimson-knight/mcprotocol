module MCProtocol
  # Carries the `_meta` envelope carried by 2026-07-28 results.
  #
  # Introduced in MCP protocol version 2026-07-28. Unknown keys are preserved
  # verbatim through `JSON::Serializable::Unmapped`.
  class ResultMetaObject
    include JSON::Serializable
    include JSON::Serializable::Unmapped

    # Identifies the server software producing the result. Servers SHOULD include
    # this on every result now that there is no `initialize` handshake in which
    # to announce themselves.
    #
    # Introduced in 2026-07-28.
    @[JSON::Field(key: "io.modelcontextprotocol/serverInfo")]
    getter server_info : Implementation?

    # Identifies the server that returned this result.
    def initialize(@server_info : Implementation? = nil)
    end
  end
end
