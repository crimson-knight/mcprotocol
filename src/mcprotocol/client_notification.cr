module MCProtocol
  # Covers client notification types across the supported revisions.
  alias ClientNotification = CancelledNotification | InitializedNotification | ProgressNotification | RootsListChangedNotification | TaskStatusNotification
end
