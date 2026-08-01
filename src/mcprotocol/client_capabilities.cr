module MCProtocol
  # Present if the client supports listing roots.
  class ClientCapabilitiesRoots
    include JSON::Serializable
    # Whether the client supports notifications for changes to the roots list.
    getter listChanged : Bool?

    def initialize(@listChanged : Bool? = nil)
    end
  end

  # Capabilities a client may support. Known capabilities are defined here, in this schema, but this is not a closed set: any client can define its own, additional capabilities.
  class ClientCapabilities
    include JSON::Serializable

    # Present if the client supports the (experimental) task augmentation.
    #
    # Introduced in MCP protocol version 2025-11-25; removed from core in
    # 2026-07-28, where it moved under `extensions`.
    property tasks : JSON::Any? = nil

    # Optional MCP extensions the client supports, keyed by extension identifier
    # (e.g. `"io.modelcontextprotocol/tasks"`).
    #
    # Introduced in MCP protocol version 2026-07-28.
    property extensions : Hash(String, JSONObject)? = nil
    # Present if the client supports elicitation from the server.
    @[JSON::Field(key: "elicitation")]
    getter elicitation : JSON::Any?
    # Experimental, non-standard capabilities that the client supports.
    getter experimental : JSON::Any?
    # Present if the client supports listing roots.
    getter roots : ClientCapabilitiesRoots?
    # Present if the client supports sampling from an LLM.
    getter sampling : JSON::Any?

    def initialize(@elicitation : JSON::Any? = nil, @experimental : JSON::Any? = nil, @roots : ClientCapabilitiesRoots? = nil, @sampling : JSON::Any? = nil)
    end
  end
end
