module MCProtocol
  # Checks the single JSON-RPC version supported by MCP.
  module RPCVersionConverter
    # Reads the JSON-RPC literal.
    def self.from_json(parser : JSON::PullParser) : String
      version = parser.read_string
      parser.raise(%(expected jsonrpc "2.0", got #{version.inspect})) unless version == "2.0"
      version
    end

    # Writes the validated version.
    def self.to_json(version : String, builder : JSON::Builder) : Nil
      builder.string(version)
    end
  end

  # Checks the wire type while retaining the existing RequestId API.
  module RequestIdConverter
    # Reads a string or integer identifier.
    def self.from_json(parser : JSON::PullParser) : RequestId
      case parser.kind
      when .string? then JSON::Any.new(parser.read_string)
      when .int?    then JSON::Any.new(parser.read_int)
      else               parser.raise("expected string or integer request id")
      end
    end

    # Writes the identifier in its original representation.
    def self.to_json(id : RequestId, builder : JSON::Builder) : Nil
      id.to_json(builder)
    end
  end
end
