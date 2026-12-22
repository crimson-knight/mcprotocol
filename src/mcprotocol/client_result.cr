require "./elicit_result"

module MCProtocol
  # Covers client result types across the supported revisions.
  alias ClientResult = Result | CreateMessageResult | ListRootsResult | ElicitResult | GetTaskResult | GetTaskPayloadResult | CancelTaskResult | ListTasksResult | CreateTaskResult
end
