require "json"

module MCProtocol
  # A reference to a resource or resource template definition.
  class ResourceTemplateReference
    include JSON::Serializable

    # The type identifier for resource template references
    @[JSON::Field(key: "type")]
    getter type : String

    # The URI or URI template of the resource
    @[JSON::Field(key: "uri")]
    getter uri : String

    def initialize(@uri : String)
      @type = "ref/resource"
    end

    # Checks the field type before union dispatch accepts this branch.
    def after_initialize : Nil
      unless @type == "ref/resource"
        raise JSON::SerializableError.new("expected type \"ref/resource\", got #{@type.inspect}", self.class.to_s, nil, 0, 0, nil)
      end
    end
  end
end
