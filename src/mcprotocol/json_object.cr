module MCProtocol
  # Holds a JSON object with arbitrary keys. Introduced in MCP protocol version
  # 2026-07-28 (`JSONObject`), used by `ClientCapabilities#extensions` and
  # `ServerCapabilities#extensions`.
  alias JSONObject = Hash(String, JSON::Any)
end
