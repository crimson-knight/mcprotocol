require "./text_content"
require "./image_content"
require "./resource_link"
require "./audio_content"
require "./embedded_resource"

module MCProtocol
  # Union type for all content blocks in the MCP protocol.
  # Used in prompt messages, tool results, and other content contexts.
  alias ContentBlock = TextContent | ImageContent | AudioContent | ResourceLink | EmbeddedResource
end
