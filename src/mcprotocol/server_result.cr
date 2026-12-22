module MCProtocol
  # Covers server result types across the supported revisions.
  alias ServerResult = Result | InitializeResult | ListResourcesResult | ListResourceTemplatesResult | ReadResourceResult | ListPromptsResult | GetPromptResult | ListToolsResult | CallToolResult | CompleteResult | GetTaskResult | GetTaskPayloadResult | CancelTaskResult | ListTasksResult | CreateTaskResult | InputRequiredResult | DiscoverResult | SubscriptionsListenResult
end
