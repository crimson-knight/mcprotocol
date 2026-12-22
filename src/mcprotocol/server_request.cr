require "./elicit_request"

module MCProtocol
  # Covers server request types across the supported revisions.
  alias ServerRequest = PingRequest | CreateMessageRequest | ListRootsRequest | ElicitRequest | GetTaskRequest | GetTaskPayloadRequest | CancelTaskRequest | ListTasksRequest
end
