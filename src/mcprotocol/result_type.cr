module MCProtocol
  # Indicates the type of a `Result`, allowing the client to determine how to
  # parse the response.
  #
  # Introduced in MCP protocol version 2026-07-28. Servers implementing 2026-07-28
  # MUST include `resultType` on every result. For backward compatibility, a client
  # receiving a result from an earlier-protocol server (which omits the field) MUST
  # treat the absent value as `COMPLETE`.
  module ResultType
    # The request completed successfully and the result carries the final content.
    COMPLETE = "complete"

    # The request needs more input; the result is an `InputRequiredResult`
    # carrying the requests the client must satisfy before retrying.
    INPUT_REQUIRED = "input_required"

    ALL = [COMPLETE, INPUT_REQUIRED]

    # Normalizes a possibly-absent `resultType`, applying the 2026-07-28
    # backward-compatibility rule that a missing value means `"complete"`.
    def self.normalize(value : String?) : String
      value.nil? ? COMPLETE : value
    end
  end
end
