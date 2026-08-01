module MCProtocol
  # Common params carried by any request.
  #
  # Introduced as a named type in MCP protocol version 2025-11-25, where `_meta`
  # was an open object. In 2026-07-28 `_meta` became **required** and is typed as
  # `RequestMetaObject`, because it now carries the protocol version and client
  # capabilities that the removed `initialize` handshake used to establish.
  #
  # Modelled here as optional so that a single type serves 2025-06-18,
  # 2025-11-25 and 2026-07-28 peers.
  class RequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : RequestMetaObject?

    def initialize(@meta : RequestMetaObject? = nil)
    end
  end
end
