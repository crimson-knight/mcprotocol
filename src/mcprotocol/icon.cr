module MCProtocol
  # An optionally-sized icon that can be displayed in a user interface.
  #
  # Introduced in MCP protocol version 2025-11-25. Attached to `Implementation`,
  # `Prompt`, `Resource`, `ResourceTemplate`, `ResourceLink` and `Tool` via their
  # `icons` field (the schema's `Icons` mixin interface).
  struct Icon
    include JSON::Serializable

    # A standard URI pointing to an icon resource. MUST be one of `http(s):`,
    # `data:` (base64-encoded image data) or a resource URI the server exposes.
    #
    # Introduced in 2025-11-25.
    getter src : String

    # Optional MIME type override, for cases where the source URI does not carry
    # a reliable content type.
    #
    # Introduced in 2025-11-25.
    getter mimeType : String?

    # Optional array of strings that specify sizes at which the icon can be used,
    # in the same format as the HTML `sizes` attribute (e.g. `["48x48", "any"]`).
    #
    # Introduced in 2025-11-25.
    getter sizes : Array(String)?

    # Optional specifier for the theme this icon is designed for: `"light"` or
    # `"dark"`. When absent the icon is theme-agnostic.
    #
    # Introduced in 2025-11-25.
    getter theme : String?

    # Describes an icon and its presentation options.
    def initialize(@src : String, @mimeType : String? = nil, @sizes : Array(String)? = nil, @theme : String? = nil)
    end

    # Checks the allowed theme values on the wire.
    def after_initialize : Nil
      if @theme && @theme != "dark" && @theme != "light"
        raise JSON::SerializableError.new("invalid theme: #{@theme.inspect}", self.class.to_s, "theme", 0, 0, nil)
      end
    end
  end
end
