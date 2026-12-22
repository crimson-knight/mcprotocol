require "./text_content"
require "./image_content"
require "./audio_content"
require "./tool_use_content"
require "./tool_result_content"

module MCProtocol
  # Describes the content a sampling message may carry.
  #
  # Introduced as a named union in MCP protocol version 2025-11-25, which widened
  # sampling messages beyond text and images to carry `tool_use` and `tool_result`
  # blocks for client-side agentic loops.
  alias SamplingMessageContentBlock = TextContent | ImageContent | AudioContent | ToolUseContent | ToolResultContent
end
