module MCProtocol
  # Supplies a URL to open so
  # the user can complete an interaction out of band (an OAuth consent screen, a
  # payment flow, a web form).
  #
  # Introduced in MCP protocol version 2025-11-25.
  class ElicitRequestURLParams
    include JSON::Serializable

    @[JSON::Field(key: "_meta")]
    getter meta : Hash(String, JSON::Any)?

    # The message to present to the user alongside the link.
    getter message : String

    # Always `"url"`. Required — this is what distinguishes URL mode from form mode.
    #
    # Introduced in 2025-11-25.
    getter mode : String

    # The URL the client should open.
    #
    # Introduced in 2025-11-25.
    getter url : String

    # Correlation id for the matching `notifications/elicitation/complete`.
    #
    # Introduced in 2025-11-25 and REMOVED in 2026-07-28: under Multi Round-Trip
    # Requests the client learns the outcome by retrying the original request, so
    # servers encode their own correlation id in `requestState` instead.
    getter elicitationId : String?

    # Present when the client asked for this elicitation to run as a task.
    #
    # Introduced in 2025-11-25; removed from core in 2026-07-28.
    getter task : TaskMetadata?

    # Pairs the prompt with a URL and optional correlation ID.
    def initialize(@message : String, @url : String, @elicitationId : String? = nil, @mode : String = "url", @task : TaskMetadata? = nil, @meta : Hash(String, JSON::Any)? = nil)
    end

    # Validates the discriminator on decoded messages.
    def after_initialize : Nil
      unless @mode == "url"
        raise JSON::SerializableError.new("expected mode \"url\", got #{@mode.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
