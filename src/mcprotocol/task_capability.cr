module MCProtocol
  # Marks a supported task operation and preserves vendor-specific options.
  struct TaskCapability
    include JSON::Serializable
    include JSON::Serializable::Unmapped

    # Advertises support without extra options.
    def initialize
    end
  end
end
