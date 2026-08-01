require "json"
require "uri"
require "./mcprotocol/**"

# JSON converter for URI type
module MCProtocol::URIConverter
  def self.from_json(parser : JSON::PullParser) : URI
    URI.parse(parser.read_string)
  end

  def self.to_json(uri : URI, builder : JSON::Builder)
    builder.string(uri.to_s)
  end
end

module MCProtocol
  VERSION = "1.0.0"

  # ---------------------------------------------------------------------------
  # MCP protocol version constants
  #
  # Each revision is named explicitly so callers never have to guess what
  # `PROTOCOL_VERSION` happens to point at today.
  # ---------------------------------------------------------------------------

  # The stateless revision: no `initialize` handshake, no `Mcp-Session-Id`,
  # per-request `_meta`, `server/discover`, MRTR and cache hints.
  PROTOCOL_VERSION_2026_07_28 = "2026-07-28"
  # Adds tasks, icons, URL-mode elicitation and tool calls in sampling.
  PROTOCOL_VERSION_2025_11_25 = "2025-11-25"
  # Adds elicitation, structured tool output and `_meta` conventions.
  PROTOCOL_VERSION_2025_06_18 = "2025-06-18"
  # Retained for identification only; no longer advertised as supported.
  PROTOCOL_VERSION_2025_03_26 = "2025-03-26"

  # The newest revision this shard implements.
  PROTOCOL_VERSION = PROTOCOL_VERSION_2026_07_28

  # The revision immediately below `PROTOCOL_VERSION`.
  #
  # NOTE: the *value* of this constant changed in this release, from
  # "2025-03-26" to "2025-11-25", because `PROTOCOL_VERSION` moved up two
  # revisions. Use the explicit `PROTOCOL_VERSION_*` constants if you need a
  # fixed value.
  PREVIOUS_PROTOCOL_VERSION = PROTOCOL_VERSION_2025_11_25

  # The oldest revision this shard still has constants for.
  LEGACY_PROTOCOL_VERSION = PROTOCOL_VERSION_2025_03_26

  # Versions this shard advertises and will negotiate, newest first.
  SUPPORTED_PROTOCOL_VERSIONS = [
    PROTOCOL_VERSION_2026_07_28,
    PROTOCOL_VERSION_2025_11_25,
    PROTOCOL_VERSION_2025_06_18,
  ]

  # Every version this shard can name, including ones it will not negotiate.
  KNOWN_PROTOCOL_VERSIONS = SUPPORTED_PROTOCOL_VERSIONS + [PROTOCOL_VERSION_2025_03_26]

  # Methods valid in each supported revision.
  METHODS_BY_PROTOCOL_VERSION = {
    PROTOCOL_VERSION_2026_07_28 => [
      "server/discover", "subscriptions/listen", "resources/list",
      "resources/templates/list", "resources/read", "prompts/list", "prompts/get",
      "tools/list", "tools/call", "completion/complete", "sampling/createMessage",
      "roots/list", "elicitation/create",
      "notifications/cancelled", "notifications/progress", "notifications/message",
      "notifications/prompts/list_changed", "notifications/resources/list_changed",
      "notifications/resources/updated", "notifications/tools/list_changed",
      "notifications/subscriptions/acknowledged",
    ],
    PROTOCOL_VERSION_2025_11_25 => [
      "initialize", "ping", "resources/list", "resources/templates/list",
      "resources/read", "resources/subscribe", "resources/unsubscribe",
      "prompts/list", "prompts/get", "tools/list", "tools/call",
      "logging/setLevel", "completion/complete", "sampling/createMessage",
      "roots/list", "elicitation/create",
      "tasks/get", "tasks/list", "tasks/cancel", "tasks/result",
      "notifications/cancelled", "notifications/initialized", "notifications/progress",
      "notifications/message", "notifications/prompts/list_changed",
      "notifications/resources/list_changed", "notifications/resources/updated",
      "notifications/roots/list_changed", "notifications/tools/list_changed",
      "notifications/tasks/status", "notifications/elicitation/complete",
    ],
    PROTOCOL_VERSION_2025_06_18 => [
      "initialize", "ping", "resources/list", "resources/templates/list",
      "resources/read", "resources/subscribe", "resources/unsubscribe",
      "prompts/list", "prompts/get", "tools/list", "tools/call",
      "logging/setLevel", "completion/complete", "sampling/createMessage",
      "roots/list", "elicitation/create",
      "notifications/cancelled", "notifications/initialized", "notifications/progress",
      "notifications/message", "notifications/prompts/list_changed",
      "notifications/resources/list_changed", "notifications/resources/updated",
      "notifications/roots/list_changed", "notifications/tools/list_changed",
    ],
  }

  # Hand-rolled
  METHOD_TYPES = {
    "initialize" => {
      InitializeRequest, InitializeResult, InitializeRequestParams,
    },
    "ping" => {
      PingRequest, Nil, JSON::Any?,
    },
    "resources/list" => {
      ListResourcesRequest, ListResourcesResult, ListResourcesRequestParams,
    },
    "resources/templates/list" => {
      ListResourceTemplatesRequest, ListResourcesResult, ListResourcesRequestParams,
    },
    "resources/read" => {
      ReadResourceRequest, ReadResourceResult, ReadResourceRequestParams,
    },
    "resources/subscribe" => {
      SubscribeRequest, Nil, SubscribeRequestParams,
    },
    "resources/unsubscribe" => {
      UnsubscribeRequest, Nil, UnsubscribeRequestParams,
    },
    "prompts/list" => {
      ListPromptsRequest, ListPromptsResult, ListPromptsRequestParams,
    },
    "prompts/get" => {
      GetPromptRequest, GetPromptResult, GetPromptRequestParams,
    },
    "tools/list" => {
      ListToolsRequest, ListToolsResult, ListToolsRequestParams,
    },
    "tools/call" => {
      CallToolRequest, CallToolResult, CallToolRequestParams,
    },
    "logging/setLevel" => {
      SetLevelRequest, Nil, SetLevelRequestParams,
    },
    "completion/complete" => {
      CompleteRequest, CompleteResult, CompleteRequestParams,
    },
    "notifications/cancelled" => {
      CancelledNotification, Nil, CancelledNotificationParams,
    },
    "sampling/createMessage" => {
      CreateMessageRequest, CreateMessageResult, CreateMessageRequestParams,
    },
    "notifications/initialized" => {
      InitializedNotification, Nil, JSON::Any?,
    },
    "notifications/message" => {
      LoggingMessageNotification, Nil, LoggingMessageNotificationParams,
    },
    "notifications/progress" => {
      ProgressNotification, Nil, ProgressNotificationParams,
    },
    "notifications/prompts/list_changed" => {
      PromptListChangedNotification, Nil, JSON::Any?,
    },
    "notifications/resources/list_changed" => {
      ResourceListChangedNotification, Nil, JSON::Any?,
    },
    "notifications/resources/updated" => {
      ResourceUpdatedNotification, Nil, ResourceUpdatedNotificationParams,
    },
    "notifications/roots/list_changed" => {
      RootsListChangedNotification, Nil, JSON::Any?,
    },
    "notifications/tools/list_changed" => {
      ToolListChangedNotification, Nil, JSON::Any?,
    },
    "elicitation/create" => {
      ElicitRequest, ElicitResult, JSON::Any?,
    },
    # Introduced in 2026-07-28
    "server/discover" => {
      DiscoverRequest, DiscoverResult, RequestParams,
    },
    "subscriptions/listen" => {
      SubscriptionsListenRequest, SubscriptionsListenResult, SubscriptionsListenRequestParams,
    },
    "notifications/subscriptions/acknowledged" => {
      SubscriptionsAcknowledgedNotification, Nil, SubscriptionsAcknowledgedNotificationParams,
    },
    # Introduced in 2025-11-25
    "tasks/get" => {
      GetTaskRequest, GetTaskResult, GetTaskRequestParams,
    },
    "tasks/list" => {
      ListTasksRequest, ListTasksResult, PaginatedRequestParams,
    },
    "tasks/cancel" => {
      CancelTaskRequest, CancelTaskResult, CancelTaskRequestParams,
    },
    "tasks/result" => {
      GetTaskPayloadRequest, GetTaskPayloadResult, GetTaskPayloadRequestParams,
    },
    "notifications/tasks/status" => {
      TaskStatusNotification, Nil, TaskStatusNotificationParams,
    },
    "notifications/elicitation/complete" => {
      ElicitationCompleteNotification, Nil, ElicitationCompleteNotificationParams,
    },
  }

  class ParseError < Exception
  end

  class UnsupportedProtocolVersionError < Exception
  end

  # Negotiates a single client-requested version.
  #
  # Returns the newest version this shard supports when `requested_version` is
  # nil, the version itself when it is supported, and raises otherwise.
  def self.negotiate_protocol_version(requested_version : String?) : String
    return PROTOCOL_VERSION if requested_version.nil?

    if SUPPORTED_PROTOCOL_VERSIONS.includes?(requested_version)
      requested_version
    else
      raise UnsupportedProtocolVersionError.new("Unsupported protocol version: #{requested_version}. Supported versions: #{SUPPORTED_PROTOCOL_VERSIONS.join(", ")}")
    end
  end

  # Negotiates against a list of versions the peer advertises, returning the
  # highest version both sides support.
  #
  # This is the form `server/discover` calls for: from 2026-07-28 a server
  # advertises every version it speaks in `DiscoverResult#supportedVersions` and
  # the client picks. `supported` is ordered newest-first, and that order decides
  # precedence.
  def self.negotiate_protocol_version(requested_versions : Enumerable(String), supported : Array(String) = SUPPORTED_PROTOCOL_VERSIONS) : String
    offered = requested_versions.to_a
    best = supported.find { |version| offered.includes?(version) }
    return best if best

    raise UnsupportedProtocolVersionError.new("No mutually supported protocol version. Peer offered: #{offered.join(", ")}. Supported versions: #{supported.join(", ")}")
  end

  # Whether `method` is part of the given protocol revision.
  def self.method_available?(method : String, protocol_version : String = PROTOCOL_VERSION) : Bool
    methods = METHODS_BY_PROTOCOL_VERSION[protocol_version]?
    return false if methods.nil?
    methods.includes?(method)
  end

  # Whether a named feature exists in the given protocol revision.
  def self.feature_available?(feature : String, protocol_version : String = PROTOCOL_VERSION) : Bool
    case feature
    when "basic_protocol", "content_blocks"
      KNOWN_PROTOCOL_VERSIONS.includes?(protocol_version)
    when "elicitation", "meta_fields", "base_metadata_pattern", "enhanced_tools"
      # Introduced in 2025-06-18 and carried forward.
      SUPPORTED_PROTOCOL_VERSIONS.includes?(protocol_version)
    when "icons", "tool_calls_in_sampling", "url_elicitation"
      # Introduced in 2025-11-25 and carried forward.
      protocol_version == PROTOCOL_VERSION_2025_11_25 || protocol_version == PROTOCOL_VERSION_2026_07_28
    when "tasks"
      # Core in 2025-11-25 only; moved to an extension in 2026-07-28.
      protocol_version == PROTOCOL_VERSION_2025_11_25
    when "stateless", "server_discover", "mrtr", "cache_hints", "subscriptions_listen", "extensions"
      # Introduced in 2026-07-28.
      protocol_version == PROTOCOL_VERSION_2026_07_28
    when "initialize_handshake", "sessions", "logging_set_level", "resource_subscribe"
      # Removed in 2026-07-28.
      KNOWN_PROTOCOL_VERSIONS.includes?(protocol_version) && protocol_version != PROTOCOL_VERSION_2026_07_28
    else
      false
    end
  end

  # Enhanced message parser with protocol version support
  def self.parse_message(data : String, method : String? = nil, *, as obj_type = nil, protocol_version : String = PROTOCOL_VERSION) : ClientRequest
    json = JSON.parse(data)
    json_h = json.as_h

    if method.nil?
      method = json_h["method"]?.try(&.as_s) || nil
    end

    if obj_type
      # already have type
      # elsif json_h["result"]?.try(&.as_h?) || json_h["result"]?.try(&.as_a?)
      #   raise ParseError.new("Method cannot be nil (found result)") if method.nil?

      #   obj_type = METHOD_TYPES[method][1]
    elsif json_h["error"]?.try(&.as_h?)
      obj_type = JSONRPCError
    else
      raise ParseError.new("Method cannot be nil") if method.nil?

      # Check if method is available in the protocol version
      if method == "elicitation/create" && !feature_available?("elicitation", protocol_version)
        raise UnsupportedProtocolVersionError.new("Elicitation not supported in protocol version #{protocol_version}")
      end

      method_mapping = METHOD_TYPES[method]?
      raise ParseError.new("Unknown method: #{method}") if method_mapping.nil?

      obj_type = method_mapping[0]
    end

    obj_type.from_json(data).as(ClientRequest)
  end
end
