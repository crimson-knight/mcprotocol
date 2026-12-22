require "./create_message_request"
require "./elicit_request"
require "./list_roots_request"

module MCProtocol
  # Requests additional input inside an `InputRequiredResult` during a retry.
  #
  # Introduced in MCP protocol version 2026-07-28. MRTR replaces server-initiated
  # requests: instead of the server sending `roots/list`, `sampling/createMessage`
  # or `elicitation/create` down the wire, it returns them to the client, which
  # answers them on a retry of the original request.
  alias InputRequest = CreateMessageRequest | ElicitRequest | ListRootsRequest
end
