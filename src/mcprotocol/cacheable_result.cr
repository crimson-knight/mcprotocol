module MCProtocol
  # A result that carries a time-to-live hint for client-side caching.
  #
  # Introduced in MCP protocol version 2026-07-28, which **requires** `ttlMs` and
  # `cacheScope` on the results of `tools/list`, `prompts/list`, `resources/list`,
  # `resources/read` and `resources/templates/list`. The hints complement the
  # existing `listChanged` notifications and let clients stop polling.
  class CacheableResult
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : ResultMetaObject?

    # Always `"complete"` for a cacheable result. Required in 2026-07-28.
    getter resultType : String = ResultType::COMPLETE

    # Freshness hint in milliseconds, analogous to HTTP `Cache-Control: max-age`.
    # `0` means the response SHOULD be considered immediately stale.
    #
    # Introduced in 2026-07-28.
    getter ttlMs : Int64 = 0_i64

    # `"public"` — the response holds no user-specific data and MAY be cached by
    # shared intermediaries across authorization contexts; or `"private"` — it MAY
    # be reused only within the same authorization context.
    #
    # Introduced in 2026-07-28.
    getter cacheScope : String = "public"

    def initialize(@ttlMs : Int64 = 0_i64, @cacheScope : String = "public", @resultType : String = ResultType::COMPLETE, @meta : ResultMetaObject? = nil)
    end
  end
end
