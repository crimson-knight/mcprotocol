module MCProtocol
  # Sent from the server to request a list of root URIs from the client. Roots allow
  # servers to ask for specific directories or files to operate on. A common example
  # for roots is providing a set of repositories or directories a server should operate
  # on.
  #
  # This request is typically used when the server needs to understand the file system
  # structure or access specific locations that the client has permission to read from.
  class ListRootsRequest
    include JSON::Serializable
    # JSON-RPC envelope fields. From MCP protocol version 2025-11-25 the schema
    # models these on the message type itself rather than only on a wrapper.
    # Settable so a client can assign an id before sending.
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    property id : RequestId? = nil
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String?
    getter method : String
    getter params : JSON::Any?

    def initialize(@params : JSON::Any? = nil)
      @method = "roots/list"
    end

    # Guards union dispatch: `ListRootsRequest` has no required fields, so without
    # this it would match any object inside the `InputRequest` union.
    # Validates the discriminator on decoded messages.
    def after_initialize : Nil
      unless @method == "roots/list"
        raise JSON::SerializableError.new("expected method \"roots/list\", got #{@method.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
