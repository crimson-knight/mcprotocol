module MCProtocol
  # Represents an open-ended `_meta` object. Keys are namespaced strings; the
  # `io.modelcontextprotocol/` prefix is reserved by the specification.
  #
  # Named explicitly by the 2026-07-28 schema, which promoted `_meta` from an
  # incidental extension point to the carrier of protocol version, client
  # identity and capabilities on every request.
  alias MetaObject = Hash(String, JSON::Any)
end
