module MCProtocol
  # Describes the client and protocol revision for one 2026-07-28 request.
  #
  # Introduced in MCP protocol version 2026-07-28, which removed the
  # `initialize` / `notifications/initialized` handshake and made every request
  # self-describing. Unknown keys (for example the OpenTelemetry `traceparent`,
  # `tracestate` and `baggage` conventions) are preserved verbatim through
  # `JSON::Serializable::Unmapped` so intermediaries do not lose them.
  class RequestMetaObject
    include JSON::Serializable
    include JSON::Serializable::Unmapped

    # The MCP protocol version in use for this request. Required.
    #
    # Over the HTTP transport this MUST match the `MCP-Protocol-Version` header
    # or the server MUST reply `400 Bad Request`.
    #
    # Introduced in 2026-07-28.
    @[JSON::Field(key: "io.modelcontextprotocol/protocolVersion")]
    getter protocol_version : String

    # The client's capabilities for this specific request. Required.
    #
    # Capabilities are declared per-request rather than once at initialization;
    # an empty object means the client supports no optional capabilities, and
    # servers MUST NOT infer capabilities from prior requests.
    #
    # Introduced in 2026-07-28.
    @[JSON::Field(key: "io.modelcontextprotocol/clientCapabilities")]
    getter client_capabilities : ClientCapabilities

    # Identifies the client software making the request. Self-reported and not
    # verified by the protocol; intended for display, logging and debugging only.
    #
    # Introduced in 2026-07-28.
    @[JSON::Field(key: "io.modelcontextprotocol/clientInfo")]
    getter client_info : Implementation?

    # The desired log level for this request. If absent the server MUST NOT emit
    # `notifications/message` for this request. Replaces the removed
    # `logging/setLevel` RPC.
    #
    # Introduced in 2026-07-28.
    @[JSON::Field(key: "io.modelcontextprotocol/logLevel")]
    getter log_level : LoggingLevel?

    # Opt-in token for `notifications/progress` relating to this request.
    getter progressToken : ProgressToken?

    # Declares the version and capabilities for one request.
    def initialize(@protocol_version : String, @client_capabilities : ClientCapabilities, @client_info : Implementation? = nil, @log_level : LoggingLevel? = nil, @progressToken : ProgressToken? = nil)
    end
  end
end

module MCProtocol
  # Carries pre-2026 progress metadata without inventing a version or capabilities.
  struct LegacyRequestMetaObject
    include JSON::Serializable
    include JSON::Serializable::Unmapped

    getter progressToken : ProgressToken?

    # Builds metadata for a stateful peer.
    def initialize(@progressToken : ProgressToken? = nil)
    end

    # Prevents a malformed modern envelope from falling back to the legacy arm.
    def after_initialize : Nil
      if json_unmapped.has_key?("io.modelcontextprotocol/protocolVersion") || json_unmapped.has_key?("io.modelcontextprotocol/clientCapabilities")
        raise JSON::SerializableError.new("expected complete request metadata", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end

  # Accepts either generation of per-request metadata.
  alias RequestMetadata = RequestMetaObject | LegacyRequestMetaObject
end
