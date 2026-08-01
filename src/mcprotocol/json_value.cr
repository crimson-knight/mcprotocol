module MCProtocol
  # Any JSON value. Named explicitly by the 2026-07-28 schema (`JSONValue`) when
  # `structuredContent` and the tool schemas were loosened to accept any JSON.
  #
  # Introduced in 2026-07-28. Modelled as `JSON::Any`, which already represents
  # the full JSON value space in Crystal.
  alias JSONValue = JSON::Any
end
