require "./sampling_message_content_block"

module MCProtocol
  # Describes a message issued to or received from an LLM API.
  class SamplingMessage
    include JSON::Serializable

    # Reserved for implementation-specific metadata.
    #
    # Introduced in MCP protocol version 2025-11-25.
    @[JSON::Field(key: "_meta")]
    property meta : Hash(String, JSON::Any)? = nil
    getter content : SamplingMessageContentBlock | Array(SamplingMessageContentBlock)
    getter role : Role

    def initialize(@content : SamplingMessageContentBlock | Array(SamplingMessageContentBlock), @role : Role)
    end
  end
end
