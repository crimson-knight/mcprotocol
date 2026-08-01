module MCProtocol
  # Present if the server offers any prompt templates.
  class ServerCapabilitiesPrompts
    include JSON::Serializable
    # Whether this server supports notifications for changes to the prompt list.
    getter listChanged : Bool?

    def initialize(@listChanged : Bool? = nil)
    end
  end

  # Present if the server offers any resources to read.
  class ServerCapabilitiesResources
    include JSON::Serializable
    # Whether this server supports notifications for changes to the resource list.
    getter listChanged : Bool?
    # Whether this server supports subscribing to resource updates.
    getter subscribe : Bool?

    def initialize(@listChanged : Bool? = nil, @subscribe : Bool? = nil)
    end
  end

  # Present if the server offers any tools to call.
  class ServerCapabilitiesTools
    include JSON::Serializable
    # Whether this server supports notifications for changes to the tool list.
    getter listChanged : Bool?

    def initialize(@listChanged : Bool? = nil)
    end
  end

  # Capabilities that a server may support. Known capabilities are defined here, in this schema, but this is not a closed set: any server can define its own, additional capabilities.
  class ServerCapabilities
    include JSON::Serializable

    # Present if the server supports the (experimental) task augmentation.
    #
    # Introduced in MCP protocol version 2025-11-25; removed from core in
    # 2026-07-28, where it moved under `extensions`.
    property tasks : JSON::Any? = nil

    # Present if the server supports argument autocompletion suggestions.
    property completions : JSON::Any? = nil

    # Optional MCP extensions the server supports, keyed by extension identifier
    # (e.g. `"io.modelcontextprotocol/tasks"`).
    #
    # Introduced in MCP protocol version 2026-07-28.
    property extensions : Hash(String, JSONObject)? = nil
    # Experimental, non-standard capabilities that the server supports.
    getter experimental : JSON::Any?
    # Present if the server supports sending log messages to the client.
    getter logging : JSON::Any?
    # Present if the server offers any prompt templates.
    getter prompts : ServerCapabilitiesPrompts?
    # Present if the server offers any resources to read.
    getter resources : ServerCapabilitiesResources?
    # Present if the server offers any tools to call.
    getter tools : ServerCapabilitiesTools?

    def initialize(@experimental : JSON::Any? = nil, @logging : JSON::Any? = nil, @prompts : ServerCapabilitiesPrompts? = nil, @resources : ServerCapabilitiesResources? = nil, @tools : ServerCapabilitiesTools? = nil)
    end
  end
end
