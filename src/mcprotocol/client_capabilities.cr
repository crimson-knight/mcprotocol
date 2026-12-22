module MCProtocol
  # Present if the client supports listing roots.
  class ClientCapabilitiesRoots
    include JSON::Serializable
    # Whether the client supports notifications for changes to the roots list.
    getter listChanged : Bool?

    def initialize(@listChanged : Bool? = nil)
    end
  end

  # Indicates support for sampling tasks.
  struct SamplingTaskRequests
    include JSON::Serializable

    getter createMessage : TaskCapability?

    # Declares the supported operations.
    def initialize(@createMessage : TaskCapability? = nil)
    end
  end

  # Indicates support for elicitation tasks.
  struct ElicitationTaskRequests
    include JSON::Serializable

    getter create : TaskCapability?

    # Declares the supported operations.
    def initialize(@create : TaskCapability? = nil)
    end
  end

  # Lists the requests the client can execute as tasks.
  struct ClientTaskRequests
    include JSON::Serializable

    getter sampling : SamplingTaskRequests?
    getter elicitation : ElicitationTaskRequests?

    # Declares the supported operations.
    def initialize(@sampling : SamplingTaskRequests? = nil, @elicitation : ElicitationTaskRequests? = nil)
    end
  end

  # Describes the 2025-11-25 task capabilities of a client.
  struct ClientCapabilitiesTasks
    include JSON::Serializable

    getter list : TaskCapability?
    getter cancel : TaskCapability?
    getter requests : ClientTaskRequests?

    # Declares the supported operations.
    def initialize(@list : TaskCapability? = nil, @cancel : TaskCapability? = nil, @requests : ClientTaskRequests? = nil)
    end
  end

  # Capabilities a client may support. Known capabilities are defined here, in this schema, but this is not a closed set: any client can define its own, additional capabilities.
  class ClientCapabilities
    include JSON::Serializable
    include JSON::Serializable::Unmapped

    # Present if the client supports the (experimental) task augmentation.
    #
    # Introduced in MCP protocol version 2025-11-25; removed from core in
    # 2026-07-28, where it moved under `extensions`.
    property tasks : ClientCapabilitiesTasks? = nil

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

    def initialize(@elicitation : JSON::Any? = nil, @experimental : JSON::Any? = nil, @roots : ClientCapabilitiesRoots? = nil, @sampling : JSON::Any? = nil, @tasks : ClientCapabilitiesTasks? = nil)
    end
  end
end
