module MCProtocol
  # Lists the URL elicitations that must finish before retrying.
  struct URLElicitationRequiredData
    include JSON::Serializable
    include JSON::Serializable::Unmapped

    CODE = -32042

    getter elicitations : Array(ElicitRequestURLParams)

    # Records the required error details.
    def initialize(@elicitations : Array(ElicitRequestURLParams))
      after_initialize
    end

    # Requires correlation IDs for the 2025-11-25 error flow.
    def after_initialize : Nil
      if @elicitations.any? { |elicitation| elicitation.elicitationId.nil? }
        raise JSON::SerializableError.new("Missing JSON attribute: elicitationId", self.class.to_s, "elicitations", 0, 0, nil)
      end
    end
  end

  # Reports URLElicitationRequired failures using JSON-RPC code -32042.
  class URLElicitationRequiredError
    include JSON::Serializable

    CODE = URLElicitationRequiredData::CODE

    getter error : Errors::RequiredErrorPayload(URLElicitationRequiredData)
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    getter id : RequestId?
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    getter jsonrpc : String

    # Wraps typed error details in a JSON-RPC response.
    def initialize(@error : Errors::RequiredErrorPayload(URLElicitationRequiredData), @id : RequestId? = nil, @jsonrpc : String = "2.0")
    end

    # Builds a response with its assigned code and required data.
    def self.build(message : String, data : URLElicitationRequiredData, id : RequestId? = nil) : self
      new(Errors::RequiredErrorPayload(URLElicitationRequiredData).new(message, data), id)
    end
  end
end
