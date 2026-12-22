require "./create_message_result"
require "./elicit_result"
require "./list_roots_result"

module MCProtocol
  # Answers one `InputRequest` when a client retries its original request.
  #
  # Introduced in MCP protocol version 2026-07-28.
  alias InputResponse = CreateMessageResult | ElicitResult | ListRootsResult
end
