module MCProtocol
  # Every request a client may send, across all supported protocol versions.
  #
  # 2026-07-28 added `server/discover` and `subscriptions/listen` and removed
  # `initialize`, `ping`, `logging/setLevel`, `resources/subscribe` and
  # `resources/unsubscribe`; 2025-11-25 added the `tasks/*` family. The union
  # spans all of them so a server can parse peers of any supported version.
  alias ClientRequest = InitializeRequest | PingRequest | ListResourcesRequest | ListResourceTemplatesRequest | ReadResourceRequest | SubscribeRequest | UnsubscribeRequest | ListPromptsRequest | GetPromptRequest | ListToolsRequest | CallToolRequest | SetLevelRequest | CompleteRequest | DiscoverRequest | SubscriptionsListenRequest | GetTaskRequest | GetTaskPayloadRequest | ListTasksRequest | CancelTaskRequest
end
