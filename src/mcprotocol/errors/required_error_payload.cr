module MCProtocol::Errors
  # Couples an MCP error code to the required data for that error.
  struct RequiredErrorPayload(T)
    include JSON::Serializable

    getter code : Int32
    getter message : String
    getter data : T

    # Allocates the code defined for this payload.
    def initialize(@message : String, @data : T)
      @code = T::CODE
    end

    # Rejects an error intended for another handler.
    def after_initialize : Nil
      unless @code == T::CODE
        raise JSON::SerializableError.new("expected code #{T::CODE}, got #{@code}", self.class.to_s, "code", 0, 0, nil)
      end
    end
  end
end
