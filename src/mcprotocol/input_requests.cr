require "./input_request"

module MCProtocol
  # A map of caller-chosen keys to `InputRequest` values. The client echoes the
  # same keys back in `InputResponses` so the server can correlate them.
  #
  # Introduced in MCP protocol version 2026-07-28.
  alias InputRequests = Hash(String, InputRequest)
end
