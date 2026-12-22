module MCProtocol
  # Carries a time-to-live hint for client-side caching.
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
    getter resultType : String

    # Freshness hint in milliseconds, analogous to HTTP `Cache-Control: max-age`.
    # `0` means the response SHOULD be considered immediately stale.
    #
    # Introduced in 2026-07-28.
    getter ttlMs : UInt64

    # `"public"` — the response holds no user-specific data and MAY be cached by
    # shared intermediaries across authorization contexts; or `"private"` — it MAY
    # be reused only within the same authorization context.
    #
    # Introduced in 2026-07-28.
    getter cacheScope : String

    # Sets the cache scope and lifetime in milliseconds.
    def initialize(@ttlMs : UInt64 = 0_u64, @cacheScope : String = "public", @resultType : String = ResultType::COMPLETE, @meta : ResultMetaObject? = nil)
    end

    # Checks the allowed cacheScope values on the wire.
    def after_initialize : Nil
      if @cacheScope != "private" && @cacheScope != "public"
        raise JSON::SerializableError.new("invalid cacheScope: #{@cacheScope.inspect}", self.class.to_s, "cacheScope", 0, 0, nil)
      end
    end
  end
end
