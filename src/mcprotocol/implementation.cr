module MCProtocol
  # Describes the name and version of an MCP implementation.
  class Implementation
    include JSON::Serializable

    # A human-readable description of this implementation.
    #
    # Introduced in MCP protocol version 2025-11-25.
    property description : String? = nil

    # URL of the implementation's website.
    #
    # Introduced in MCP protocol version 2025-11-25.
    property websiteUrl : String? = nil

    # Optional set of sized icons the client can display in a user interface.
    #
    # Introduced in MCP protocol version 2025-11-25 (the schema's `Icons` mixin).
    property icons : Array(Icon)? = nil

    # Intended for programmatic or logical use, but used as a display name in past specs or fallback (if title isn't present).
    getter name : String

    # Intended for UI and end-user contexts — optimized to be human-readable and easily understood.
    # If not provided, the name field serves as the fallback for UI display.
    getter title : String?

    getter version : String

    def initialize(@name : String, @version : String, @title : String? = nil)
    end
  end
end
