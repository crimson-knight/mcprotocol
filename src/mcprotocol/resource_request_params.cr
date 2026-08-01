module MCProtocol
  # Common params for a request that targets a single resource URI.
  #
  # Introduced as a named type in MCP protocol version 2025-11-25, shared by
  # `resources/read`, `resources/subscribe` and `resources/unsubscribe`.
  class ResourceRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : Hash(String, JSON::Any)?

    # The URI of the target resource.
    @[JSON::Field(converter: MCProtocol::URIConverter)]
    getter uri : URI

    def initialize(@uri : URI, @meta : Hash(String, JSON::Any)? = nil)
    end
  end
end
