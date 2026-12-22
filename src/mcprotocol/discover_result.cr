module MCProtocol
  # Returns the result of a `server/discover` request.
  #
  # Introduced in MCP protocol version 2026-07-28. This is the stateless
  # replacement for `InitializeResult`: it advertises every protocol version the
  # server speaks, so the client can select one without a handshake.
  class DiscoverResult
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : ResultMetaObject?

    # Every MCP protocol version this server supports, so the client can pick the
    # highest it also supports. Required.
    #
    # Introduced in 2026-07-28.
    getter supportedVersions : Array(String)

    # The capabilities of the server. Required.
    #
    # Introduced in 2026-07-28 (replacing the capabilities half of the removed
    # `initialize` handshake).
    getter capabilities : ServerCapabilities

    # Natural-language guidance describing the server and its features, suitable
    # for inclusion in an LLM system prompt.
    getter instructions : String?

    # Always `"complete"` for a discover result. Required in 2026-07-28.
    getter resultType : String

    # How long (ms) the client MAY cache this discovery response. Required in
    # 2026-07-28. `0` means treat as immediately stale.
    getter ttlMs : UInt64?

    # `"public"` or `"private"`; whether shared intermediaries may cache this
    # response across authorization contexts. Required in 2026-07-28.
    getter cacheScope : String

    # Advertises versions, capabilities, and cache hints.
    def initialize(@supportedVersions : Array(String), @capabilities : ServerCapabilities, @instructions : String? = nil, @ttlMs : UInt64? = 0_u64, @cacheScope : String = "public", @resultType : String = ResultType::COMPLETE, @meta : ResultMetaObject? = nil)
    end

    # Checks the allowed cacheScope values on the wire.
    def after_initialize : Nil
      if @ttlMs.nil?
        raise JSON::SerializableError.new("Missing JSON attribute: ttlMs", self.class.to_s, "ttlMs", 0, 0, nil)
      end
      if @cacheScope != "private" && @cacheScope != "public"
        raise JSON::SerializableError.new("invalid cacheScope: #{@cacheScope.inspect}", self.class.to_s, "cacheScope", 0, 0, nil)
      end
    end
  end
end
