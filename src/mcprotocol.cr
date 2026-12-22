require "json"
require "set"
require "uri"
require "./mcprotocol/**"

# Converts between wire strings and URIs.
module MCProtocol::URIConverter
  # Reads one URI string.
  def self.from_json(parser : JSON::PullParser) : URI
    URI.parse(parser.read_string)
  end

  # Writes one URI string to the active document.
  def self.to_json(uri : URI, builder : JSON::Builder) : Nil
    builder.string(uri.to_s)
  end
end

module MCProtocol
  VERSION = "2.0.0"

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

  # The last stateful revision before tasks.
  JUNE_METHODS = Set{
    "initialize", "ping", "resources/list", "resources/templates/list",
    "resources/read", "resources/subscribe", "resources/unsubscribe",
    "prompts/list", "prompts/get", "tools/list", "tools/call",
    "logging/setLevel", "completion/complete", "sampling/createMessage",
    "roots/list", "elicitation/create",
    "notifications/cancelled", "notifications/initialized", "notifications/progress",
    "notifications/message", "notifications/prompts/list_changed",
    "notifications/resources/list_changed", "notifications/resources/updated",
    "notifications/roots/list_changed", "notifications/tools/list_changed",
  }

  # Methods valid in each supported revision.
  METHODS_BY_PROTOCOL_VERSION = {
    PROTOCOL_VERSION_2026_07_28 => Set{
      "server/discover", "subscriptions/listen", "resources/list",
      "resources/templates/list", "resources/read", "prompts/list", "prompts/get",
      "tools/list", "tools/call", "completion/complete", "sampling/createMessage",
      "roots/list", "elicitation/create",
      "notifications/cancelled", "notifications/progress", "notifications/message",
      "notifications/prompts/list_changed", "notifications/resources/list_changed",
      "notifications/resources/updated", "notifications/tools/list_changed",
      "notifications/subscriptions/acknowledged",
    },
    PROTOCOL_VERSION_2025_11_25 => Set{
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
    },
    PROTOCOL_VERSION_2025_06_18 => JUNE_METHODS,
    PROTOCOL_VERSION_2025_03_26 => JUNE_METHODS - Set{"elicitation/create"},
  }

  # Associates each method with the request or notification, result, and parameter types.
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
      ListResourceTemplatesRequest, ListResourceTemplatesResult, ListResourceTemplatesRequestParams,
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
    "roots/list" => {
      ListRootsRequest, ListRootsResult, JSON::Any?,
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
      ElicitRequest, ElicitResult, ElicitParams,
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

  # Reports a missing, unknown, or conflicting method.
  class ParseError < Exception
  end

  # Reports a negotiation failure or unavailable method.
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
  def self.negotiate_protocol_version(requested_versions : Array(String), supported : Array(String) = SUPPORTED_PROTOCOL_VERSIONS) : String
    best = supported.find { |version| requested_versions.includes?(version) }
    return best if best

    raise UnsupportedProtocolVersionError.new("No mutually supported protocol version. Peer offered: #{requested_versions.join(", ")}. Supported versions: #{supported.join(", ")}")
  end

  # Checks whether `method` is part of the given protocol revision.
  def self.method_available?(method : String, protocol_version : String = PROTOCOL_VERSION) : Bool
    methods = METHODS_BY_PROTOCOL_VERSION[protocol_version]?
    return false if methods.nil?
    methods.includes?(method)
  end

  # Records feature membership explicitly because later revisions remove features.
  private BASE_FEATURES                = Set{"basic_protocol", "content_blocks"}
  private STATEFUL_FEATURES            = Set{"initialize_handshake", "sessions", "logging_set_level", "resource_subscribe"}
  private JUNE_FEATURES                = BASE_FEATURES + Set{"elicitation", "meta_fields", "base_metadata_pattern", "enhanced_tools"}
  private NOVEMBER_FEATURES            = JUNE_FEATURES + Set{"icons", "tool_calls_in_sampling", "url_elicitation"}
  private FEATURES_BY_PROTOCOL_VERSION = {
    PROTOCOL_VERSION_2025_03_26 => BASE_FEATURES + STATEFUL_FEATURES,
    PROTOCOL_VERSION_2025_06_18 => JUNE_FEATURES + STATEFUL_FEATURES,
    PROTOCOL_VERSION_2025_11_25 => NOVEMBER_FEATURES + STATEFUL_FEATURES + Set{"tasks"},
    PROTOCOL_VERSION_2026_07_28 => NOVEMBER_FEATURES + Set{"stateless", "server_discover", "mrtr", "cache_hints", "subscriptions_listen", "extensions"},
  }

  # Checks membership in the named revision's feature set.
  def self.feature_available?(feature : String, protocol_version : String = PROTOCOL_VERSION) : Bool
    features = FEATURES_BY_PROTOCOL_VERSION[protocol_version]?
    return false unless features
    features.includes?(feature)
  end

  # Covers client and server messages and JSON-RPC errors.
  alias ParsedMessage = ClientRequest | ServerRequest | ClientNotification | ServerNotification | JSONRPCErrorResponse

  # Reads only the fields needed to choose the concrete message type.
  private struct MessageEnvelope
    include JSON::Serializable

    getter method : String?
    getter error : Error?
  end

  # Dispatches a request or notification after checking the negotiated revision.
  def self.parse_message(data : String, method : String? = nil, *, as obj_type : ParsedMessage.class | Nil = nil, protocol_version : String = PROTOCOL_VERSION) : ParsedMessage
    envelope = MessageEnvelope.from_json(data)
    if method && envelope.method && method != envelope.method
      raise ParseError.new("Method mismatch: expected #{method}, got #{envelope.method}")
    end

    method ||= envelope.method
    if method
      mapping = METHOD_TYPES[method]?
      raise ParseError.new("Unknown method: #{method}") unless mapping
      unless method_available?(method, protocol_version)
        raise UnsupportedProtocolVersionError.new("Method #{method} is unavailable in protocol version #{protocol_version}")
      end
      if obj_type && obj_type != mapping[0]
        raise ParseError.new("Wrong message type for #{method}")
      end
      mapping[0].from_json(data)
    elsif envelope.error
      JSONRPCErrorResponse.from_json(data)
    elsif obj_type
      message = obj_type.from_json(data)
      if message.responds_to?(:method) && !method_available?(message.method, protocol_version)
        raise UnsupportedProtocolVersionError.new("Method #{message.method} is unavailable in protocol version #{protocol_version}")
      end
      message
    else
      raise ParseError.new("Method cannot be nil")
    end
  end
end
