require "./boolean_schema"
require "./number_schema"
require "./string_schema"
require "./enum_schema"

module MCProtocol
  # Describes scalar fields and the two multiple-choice formats.
  # Used by the elicitation system for form validation.
  alias PrimitiveSchemaDefinition = BooleanSchema | NumberSchema | StringSchema | EnumSchema | TitledSingleSelectEnumSchema | MultiSelectEnumSchema
end
