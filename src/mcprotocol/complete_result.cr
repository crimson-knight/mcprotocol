module MCProtocol
  class CompleteResultCompletion
    include JSON::Serializable
    # Indicates whether there are additional completion options beyond those provided in the current response, even if the exact total is unknown.
    getter hasMore : Bool?
    # The total number of completion options available. This can exceed the number of values actually sent in the response.
    getter total : UInt64?
    # An array of completion values. Must not exceed 100 items.
    getter values : Array(String)

    def initialize(@values : Array(String), @hasMore : Bool? = nil, @total : UInt64? = nil)
    end

    # Enforces the maximum number of suggestions in one response.
    def after_initialize : Nil
      if @values.size > 100
        raise JSON::SerializableError.new("expected at most 100 completion values", self.class.to_s, "values", 0, 0, nil)
      end
    end
  end

  # The server's response to a completion/complete request
  class CompleteResult
    include JSON::Serializable

    # Indicates how the client should parse this result: `"complete"` or
    # `"input_required"`.
    #
    # Introduced in MCP protocol version 2026-07-28, where it is REQUIRED on every
    # result. Left optional here so results from 2025-06-18 and 2025-11-25 peers
    # still parse; an absent value MUST be treated as `"complete"`.
    property resultType : String? = nil
    # This result property is reserved by the protocol to allow clients and servers to attach additional metadata to their responses.
    getter _meta : JSON::Any?
    getter completion : CompleteResultCompletion

    def initialize(@completion : CompleteResultCompletion, @_meta : JSON::Any? = nil)
    end
  end
end
