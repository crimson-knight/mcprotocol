module MCProtocol
  class PaginatedRequestParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    property meta : RequestMetadata? = nil

    # An opaque token representing the current pagination position.
    # If provided, the server should return results starting after this cursor.
    getter cursor : String?

    def initialize(@cursor : String? = nil, @meta : RequestMetadata? = nil)
    end
  end

  class PaginatedRequest
    include JSON::Serializable
    @[JSON::Field(converter: MCProtocol::RequestIdConverter)]
    property id : RequestId? = nil
    @[JSON::Field(converter: MCProtocol::RPCVersionConverter)]
    property jsonrpc : String = "2.0"
    getter method : String
    getter params : PaginatedRequestParams?

    def initialize(@method : String, @params : PaginatedRequestParams? = nil)
    end
  end
end
