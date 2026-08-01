require "./create_message_result"
require "./elicit_result"
require "./list_roots_result"

module MCProtocol
  # One answer to an `InputRequest`, supplied by the client when it retries the
  # original request under the Multi Round-Trip Requests (MRTR) pattern.
  #
  # Introduced in MCP protocol version 2026-07-28.
  alias InputResponse = CreateMessageResult | ElicitResult | ListRootsResult
end
