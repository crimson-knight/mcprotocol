module MCProtocol
  # Every notification a server may send, across all supported protocol versions.
  alias ServerNotification = CancelledNotification | ProgressNotification | ResourceListChangedNotification | ResourceUpdatedNotification | PromptListChangedNotification | ToolListChangedNotification | LoggingMessageNotification | SubscriptionsAcknowledgedNotification | TaskStatusNotification | ElicitationCompleteNotification
end
