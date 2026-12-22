module MCProtocol
  # Specifies who should receive an audio clip and its priority.
  class AudioContentAnnotations
    include JSON::Serializable
    include AnnotationPriority
    # Describes who the intended customer of this object or data is.
    getter lastModified : String?
    getter audience : Array(Role)?
    # Describes how important this data is for operating the server.
    getter priority : Float64?

    # Records the intended audience and priority.
    def initialize(@audience : Array(Role)? = nil, @priority : Float64? = nil)
    end
  end

  # Carries audio sent to or returned by a model.
  #
  # Present in the schema since 2025-03-26 but never modeled by this shard until
  # now; required by the 2025-11-25 `SamplingMessageContentBlock` union.
  struct AudioContent
    include JSON::Serializable

    # This result property is reserved by the protocol to allow clients and servers to attach additional metadata to their responses.
    @[JSON::Field(key: "_meta", description: "See [specification/2025-06-18/basic/index#general-fields] for notes on _meta usage.")]
    getter meta : Hash(String, JSON::Any)?

    getter annotations : AudioContentAnnotations?
    # The base64-encoded audio data.
    getter data : String
    # The MIME type of the audio. Different providers may support different audio types.
    getter mimeType : String
    getter type : String

    # Pairs encoded audio with its media type.
    def initialize(@data : String, @mimeType : String, @annotations : AudioContentAnnotations? = nil, @type : String = "audio", @meta : Hash(String, JSON::Any)? = nil)
    end

    # `AudioContent` and `ImageContent` are structurally identical apart from the
    # `type` discriminator, so without this guard a union parse would silently
    # decode audio as an image. Raising `JSON::SerializableError` lets Crystal's
    # union deserializer move on to the next candidate type.
    # Validates the discriminator on decoded messages.
    def after_initialize : Nil
      unless @type == "audio"
        raise JSON::SerializableError.new("expected type \"audio\", got #{@type.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
