module MCProtocol
  # The server's response to a resources/templates/list request from the client.
  class ListResourceTemplatesResult
    include JSON::Serializable

    # Indicates how the client should parse this result: `"complete"` or
    # `"input_required"`.
    #
    # Introduced in MCP protocol version 2026-07-28, where it is REQUIRED on every
    # result. Left optional here so results from 2025-06-18 and 2025-11-25 peers
    # still parse; an absent value MUST be treated as `"complete"`.
    property resultType : String? = nil

    # Freshness hint in milliseconds; how long the client MAY cache this result.
    # `0` means treat as immediately stale.
    #
    # Introduced in MCP protocol version 2026-07-28 (the `CacheableResult` interface),
    # where it is REQUIRED on this result.
    property ttlMs : UInt64? = nil

    # `"public"` (shared intermediaries MAY cache across authorization contexts)
    # or `"private"` (reusable only within the same authorization context).
    #
    # Introduced in MCP protocol version 2026-07-28, where it is REQUIRED on this result.
    property cacheScope : String? = nil
    # This result property is reserved by the protocol to allow clients and servers to attach additional metadata to their responses.
    getter _meta : JSON::Any?
    # An opaque token representing the pagination position after the last returned result.
    # If present, there may be more results available.
    getter nextCursor : String?
    getter resourceTemplates : Array(ResourceTemplate)

    def initialize(@resourceTemplates : Array(ResourceTemplate), @_meta : JSON::Any? = nil, @nextCursor : String? = nil)
    end

    # Checks the allowed cacheScope values on the wire.
    def after_initialize : Nil
      if @cacheScope && @cacheScope != "private" && @cacheScope != "public"
        raise JSON::SerializableError.new("invalid cacheScope: #{@cacheScope.inspect}", self.class.to_s, "cacheScope", 0, 0, nil)
      end
    end
  end
end
