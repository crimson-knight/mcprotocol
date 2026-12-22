module MCProtocol
  class PaginatedResult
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
    # An opaque token representing the pagination position after the last returned result.
    # If present, there may be more results available.
    getter nextCursor : String?

    def initialize(@_meta : JSON::Any? = nil, @nextCursor : String? = nil)
    end
  end
end
