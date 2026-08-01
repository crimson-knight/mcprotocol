require "./jsonrpc_error"

module MCProtocol
  # A JSON-RPC error object: `code`, `message` and optional `data`.
  #
  # Named `Error` by the schema from MCP protocol version 2025-11-25 onward, when
  # the error object was factored out of `JSONRPCError` so it could be reused by
  # the specialised error responses. This shard already modelled that exact shape
  # as `JSONRPCErrorError`, so `Error` is an alias rather than a duplicate type.
  #
  # NOTE: this is a JSON payload type, not an exception. The raisable
  # `MCProtocol::ParseError` and `MCProtocol::UnsupportedProtocolVersionError`
  # remain `Exception` subclasses; the schema types of the same names live under
  # `MCProtocol::Errors`.
  alias Error = JSONRPCErrorError
end
