require "./input_response"

module MCProtocol
  # A map of the same keys used in `InputRequests` to the client's answers.
  #
  # Introduced in MCP protocol version 2026-07-28.
  alias InputResponses = Hash(String, InputResponse)
end
