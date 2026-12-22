module MCProtocol
  # Signals that more input is needed before the original
  # request can be completed.
  #
  # Introduced in MCP protocol version 2026-07-28 as the core of the Multi
  # Round-Trip Requests (MRTR) pattern. At least one of `inputRequests` or
  # `requestState` MUST be present. The client answers by re-issuing the original
  # request with `inputResponses` (and the same `requestState`) in its params.
  class InputRequiredResult
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : ResultMetaObject?

    # Always `"input_required"` for this result. Required in 2026-07-28.
    getter resultType : String

    # The requests the client must satisfy before retrying.
    #
    # Introduced in 2026-07-28.
    getter inputRequests : InputRequests?

    # Opaque server-minted state to be echoed back on the retry. This is how a
    # server correlates a multi-round-trip interaction now that there are no
    # sessions; it also replaces the removed `elicitationId` field.
    #
    # Introduced in 2026-07-28.
    getter requestState : String?

    # Returns input requests or opaque retry state.
    def initialize(@inputRequests : InputRequests? = nil, @requestState : String? = nil, @resultType : String = ResultType::INPUT_REQUIRED, @meta : ResultMetaObject? = nil)
    end

    # Guards union dispatch against results whose fields are all optional.
    # Validates the discriminator on decoded messages.
    def after_initialize : Nil
      unless @resultType == ResultType::INPUT_REQUIRED
        raise JSON::SerializableError.new("expected resultType \"input_required\", got #{@resultType.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
