module MCProtocol::Errors
  # Describes the capabilities the client must provide.
  struct MissingRequiredClientCapabilityData
    include JSON::Serializable
    include JSON::Serializable::Unmapped

    CODE = -32021

    getter requiredCapabilities : ClientCapabilities

    # Records the required error details.
    def initialize(@requiredCapabilities : ClientCapabilities)
    end
  end

  # Reports MissingRequiredClientCapability failures using JSON-RPC code -32021.
  class MissingRequiredClientCapabilityError
    include JSON::Serializable

    CODE = MissingRequiredClientCapabilityData::CODE

    getter error : Errors::RequiredErrorPayload(MissingRequiredClientCapabilityData)
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId?
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String

    # Wraps typed error details in a JSON-RPC response.
    def initialize(@error : Errors::RequiredErrorPayload(MissingRequiredClientCapabilityData), @id : RequestId? = nil, @jsonrpc : String = "2.0")
    end

    # Builds a response with its assigned code and required data.
    def self.build(message : String, data : MissingRequiredClientCapabilityData, id : RequestId? = nil) : self
      new(Errors::RequiredErrorPayload(MissingRequiredClientCapabilityData).new(message, data), id)
    end
  end
end
