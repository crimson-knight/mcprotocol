module MCProtocol::Errors
  # Names the rejected version and the versions the server supports.
  struct UnsupportedProtocolVersionData
    include JSON::Serializable
    include JSON::Serializable::Unmapped

    CODE = -32022

    getter requested : String
    getter supported : Array(String)

    # Records the required error details.
    def initialize(@requested : String, @supported : Array(String))
    end
  end

  # Reports UnsupportedProtocolVersion failures using JSON-RPC code -32022.
  class UnsupportedProtocolVersionError
    include JSON::Serializable

    CODE = UnsupportedProtocolVersionData::CODE

    getter error : Errors::RequiredErrorPayload(UnsupportedProtocolVersionData)
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId?
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String

    # Wraps typed error details in a JSON-RPC response.
    def initialize(@error : Errors::RequiredErrorPayload(UnsupportedProtocolVersionData), @id : RequestId? = nil, @jsonrpc : String = "2.0")
    end

    # Builds a response with its assigned code and required data.
    def self.build(message : String, data : UnsupportedProtocolVersionData, id : RequestId? = nil) : self
      new(Errors::RequiredErrorPayload(UnsupportedProtocolVersionData).new(message, data), id)
    end
  end
end
