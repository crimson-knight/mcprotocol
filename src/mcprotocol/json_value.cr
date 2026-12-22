module MCProtocol
  # Represents the unrestricted JSON output introduced for `structuredContent`.
  #
  # Introduced in 2026-07-28. Modeled as `JSON::Any`, which already represents
  # the full JSON value space in Crystal.
  alias JSONValue = JSON::Any
end
