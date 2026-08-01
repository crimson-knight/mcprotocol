module MCProtocol
  # The server's response to a prompts/get request from the client.
  class GetPromptResult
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
    # An optional description for the prompt.
    getter description : String?
    getter messages : Array(PromptMessage)

    def initialize(@messages : Array(PromptMessage), @_meta : JSON::Any? = nil, @description : String? = nil)
    end
  end
end
