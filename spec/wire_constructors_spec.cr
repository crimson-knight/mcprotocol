require "./spec_helper"

private def golden(value : T, json : String) forall T
  expected = JSON.parse(json)
  JSON.parse(value.to_json).should eq(expected)
  JSON.parse(T.from_json(json).to_json).should eq(expected)
end

private def response(value : T, result : String) forall T
  golden(value, %({"jsonrpc":"2.0","id":1,"result":#{result}}))
  expect_raises(JSON::SerializableError, "Missing JSON attribute: result") do
    T.from_json(%({"jsonrpc":"2.0","id":1}))
  end
end

module WireConstructors
  include MCProtocol

  describe "Wire values" do
    describe ".new" do
      id = JSON::Any.new(1_i64)
      uri = URI.parse("file:///a")

      it "builds metadata and discovery requests" do
        meta = RequestMetaObject.new("2026-07-28", ClientCapabilities.new)
        params = RequestParams.new(meta)
        params.meta.should eq(meta)
        golden(DiscoverRequest.new(params, id), %({"jsonrpc":"2.0","id":1,"method":"server/discover","params":{"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}}}}))
        golden(InputResponseRequestParams.new(requestState: "s"), %({"requestState":"s"}))
        golden(ResourceRequestParams.new(uri, LegacyRequestMetaObject.new("p")), %({"uri":"file:///a","_meta":{"progressToken":"p"}}))
        golden(ResultMetaObject.new(Implementation.new("app", "1")), %({"io.modelcontextprotocol/serverInfo":{"name":"app","version":"1"}}))
        golden(NotificationParams.new(NotificationMetaObject.new(id)), %({"_meta":{"io.modelcontextprotocol/subscriptionId":1}}))
        golden(CacheableResult.new(0_u64), %({"ttlMs":0,"resultType":"complete","cacheScope":"public"}))
        golden(Icon.new("file:///a", theme: "dark"), %({"src":"file:///a","theme":"dark"}))
      end

      it "builds the typed result envelopes and both retry branches" do
        complete = CompleteResult.new(CompleteResultCompletion.new(["a"]))
        complete.completion.values.should eq(["a"])
        response(CompleteResultResponse.new(id, complete), %({"completion":{"values":["a"]}}))
        discover = DiscoverResult.new(["2026-07-28"], ServerCapabilities.new)
        response(DiscoverResultResponse.new(id, discover), %({"resultType":"complete","ttlMs":0,"cacheScope":"public","supportedVersions":["2026-07-28"],"capabilities":{}}))
        response(ListPromptsResultResponse.new(id, ListPromptsResult.new([] of Prompt)), %({"prompts":[]}))
        response(ListResourcesResultResponse.new(id, ListResourcesResult.new([] of Resource)), %({"resources":[]}))
        response(ListResourceTemplatesResultResponse.new(id, ListResourceTemplatesResult.new([] of ResourceTemplate)), %({"resourceTemplates":[]}))
        response(ListToolsResultResponse.new(id, ListToolsResult.new([] of Tool)), %({"tools":[]}))
        response(CallToolResultResponse.new(id, CallToolResult.new([] of ContentBlock)), %({"content":[]}))
        response(GetPromptResultResponse.new(id, GetPromptResult.new([] of PromptMessage)), %({"messages":[]}))
        contents = [TextResourceContents.new("a", uri), BlobResourceContents.new("AA", uri)] of TextResourceContents | BlobResourceContents
        response(ReadResourceResultResponse.new(id, ReadResourceResult.new(contents)), %({"contents":[{"uri":"file:///a","text":"a"},{"uri":"file:///a","blob":"AA"}]}))
        pending = InputRequiredResult.new(requestState: "s")
        json = %({"resultType":"input_required","requestState":"s"})
        response(CallToolResultResponse.new(id, pending), json)
        response(GetPromptResultResponse.new(id, pending), json)
        response(ReadResourceResultResponse.new(id, pending), json)
        response(JSONRPCResultResponse.new(id, Result.new), "{}")
        listen = SubscriptionsListenResult.new(SubscriptionsListenResultMetaObject.new(id))
        response(SubscriptionsListenResultResponse.new(id, listen), %({"resultType":"complete","_meta":{"io.modelcontextprotocol/subscriptionId":1}}))
      end

      it "builds subscription requests and acknowledgments" do
        filter = SubscriptionFilter.new(toolsListChanged: true)
        filter.toolsListChanged.should be_true
        golden(SubscriptionsListenRequest.new(SubscriptionsListenRequestParams.new(filter), id),
          %({"jsonrpc":"2.0","id":1,"method":"subscriptions/listen","params":{"notifications":{"toolsListChanged":true}}}))
        golden(SubscriptionsAcknowledgedNotification.new(SubscriptionsAcknowledgedNotificationParams.new(filter)),
          %({"jsonrpc":"2.0","method":"notifications/subscriptions/acknowledged","params":{"notifications":{"toolsListChanged":true}}}))
      end

      it "builds task requests, results and notifications" do
        golden(TaskAugmentedRequestParams.new(TaskMetadata.new(1_u64)), %({"task":{"ttl":1}}))
        golden(RelatedTaskMetadata.new("t"), %({"taskId":"t"}))
        golden(GetTaskRequest.new(GetTaskRequestParams.new("t"), id), %({"jsonrpc":"2.0","id":1,"method":"tasks/get","params":{"taskId":"t"}}))
        golden(GetTaskPayloadRequest.new(GetTaskPayloadRequestParams.new("t"), id), %({"jsonrpc":"2.0","id":1,"method":"tasks/result","params":{"taskId":"t"}}))
        golden(CancelTaskRequest.new(CancelTaskRequestParams.new("t"), id), %({"jsonrpc":"2.0","id":1,"method":"tasks/cancel","params":{"taskId":"t"}}))
        golden(ListTasksRequest.new(PaginatedRequestParams.new("c"), id), %({"jsonrpc":"2.0","id":1,"method":"tasks/list","params":{"cursor":"c"}}))
        task = Task.new("t", TaskStatus::Working, "a", "b")
        task.status.should eq(TaskStatus::Working)
        fields = %("taskId":"t","status":"working","createdAt":"a","lastUpdatedAt":"b","ttl":null)
        meta = {"n" => id}
        golden(CreateTaskResult.new(task, meta), %({"task":{#{fields}},"_meta":{"n":1}}))
        golden(GetTaskResult.new("t", TaskStatus::Working, "a", "b", meta: meta), %({#{fields},"_meta":{"n":1}}))
        golden(CancelTaskResult.new("t", TaskStatus::Cancelled, "a", "b", meta: meta), %({#{fields.sub("working", "cancelled")},"_meta":{"n":1}}))
        golden(GetTaskPayloadResult.new(meta), %({"_meta":{"n":1}}))
        golden(ListTasksResult.new([task], meta), %({"tasks":[{#{fields}}],"_meta":{"n":1}}))
        status = TaskStatusNotificationParams.new("t", TaskStatus::Working, "a", "b")
        golden(TaskStatusNotification.new(status), %({"jsonrpc":"2.0","method":"notifications/tasks/status","params":{#{fields}}}))
      end

      it "builds sampling messages and both elicitation modes" do
        golden(ToolChoice.new("auto"), %({"mode":"auto"}))
        golden(ToolExecution.new("required"), %({"taskSupport":"required"}))
        golden(ToolAnnotations.new(readOnlyHint: true), %({"readOnlyHint":true}))
        audio = AudioContent.new("AA", "audio/wav", AudioContentAnnotations.new)
        golden(audio, %({"type":"audio","data":"AA","mimeType":"audio/wav","annotations":{}}))
        use = ToolUseContent.new("1", "search", {} of String => JSON::Any)
        blocks = [use] of SamplingMessageContentBlock
        message = SamplingMessage.new(blocks, Role::Assistant)
        message.content.should eq(blocks)
        golden(message, %({"role":"assistant","content":[{"type":"tool_use","id":"1","name":"search","input":{}}]}))
        golden(CreateMessageResult.new(blocks, "m", Role::Assistant), %({"role":"assistant","model":"m","content":[{"type":"tool_use","id":"1","name":"search","input":{}}]}))
        golden(ToolResultContent.new("1", Array(ContentBlock).new, structuredContent: JSON::Any.new(false)), %({"type":"tool_result","toolUseId":"1","content":[],"structuredContent":false}))
        sampling = CreateMessageRequestParams.new(1_u64, Array(SamplingMessage).new, CreateMessageRequestParamsIncludeContext::ThisServer)
        golden(CreateMessageRequest.new(sampling), %({"method":"sampling/createMessage","params":{"maxTokens":1,"messages":[],"includeContext":"thisServer"}}))
        schema = ElicitRequestSchema.new({} of String => PrimitiveSchemaDefinition)
        golden(ElicitRequest.new(ElicitRequestFormParams.new("go", schema)), %({"method":"elicitation/create","params":{"mode":"form","message":"go","requestedSchema":{"type":"object","properties":{}}}}))
        golden(ElicitRequest.new(ElicitRequestURLParams.new("go", "https://example.org")), %({"method":"elicitation/create","params":{"message":"go","mode":"url","url":"https://example.org"}}))
        golden(ElicitationCompleteNotification.new(ElicitationCompleteNotificationParams.new("e")), %({"jsonrpc":"2.0","method":"notifications/elicitation/complete","params":{"elicitationId":"e"}}))
        golden(ElicitResult.new("accept", {"choices" => ["a"]} of String => String | Array(String) | Int64 | Bool), %({"action":"accept","content":{"choices":["a"]}}))
      end

      it "builds single and multiple choice forms" do
        option = EnumOption.new("a", "A")
        option.value.should eq("a")
        golden(TitledSingleSelectEnumSchema.new([option]), %({"type":"string","oneOf":[{"const":"a","title":"A"}]}))
        golden(MultiSelectEnumSchema.new(TitledEnumItems.new([option])), %({"type":"array","items":{"anyOf":[{"const":"a","title":"A"}]}}))
      end

      it "builds standard JSON-RPC errors" do
        Errors::ParseError.new("bad").data.should be_nil
        golden(Errors::ParseError.new("bad"), %({"code":-32700,"message":"bad"}))
        golden(Errors::InvalidRequestError.new("bad"), %({"code":-32600,"message":"bad"}))
        golden(Errors::MethodNotFoundError.new("bad"), %({"code":-32601,"message":"bad"}))
        golden(Errors::InvalidParamsError.new("bad"), %({"code":-32602,"message":"bad"}))
        golden(Errors::InternalError.new("bad"), %({"code":-32603,"message":"bad"}))
        golden(JSONRPCErrorResponse.new(MCProtocol::Error.new(-32700_i64, "bad")), %({"jsonrpc":"2.0","error":{"code":-32700,"message":"bad"}}))
      end

      context "at the boundary" do
        it "retains empty legacy parameters and annotations" do
          AnnotatedAnnotations.new.priority.should be_nil
          golden(Annotated.new(AnnotatedAnnotations.new), %({"annotations":{}}))
          golden(EmbeddedResource.new(TextResourceContents.new("a", uri), EmbeddedResourceAnnotations.new), %({"annotations":{},"type":"resource","resource":{"uri":"file:///a","text":"a"}}))
          golden(ImageContent.new("a", "image/png", ImageContentAnnotations.new), %({"annotations":{},"type":"image","data":"a","mimeType":"image/png"}))
          golden(TextContent.new("a", TextContentAnnotations.new), %({"annotations":{},"type":"text","text":"a"}))
          golden(Resource.new("a", uri, ResourceAnnotations.new), %({"annotations":{},"name":"a","uri":"file:///a"}))
          golden(ResourceTemplate.new("a", uri, ResourceTemplateAnnotations.new), %({"annotations":{},"name":"a","uriTemplate":"file:///a"}))
          golden(ResourceContents.new(uri), %({"uri":"file:///a"}))
          golden(Root.new(uri), %({"uri":"file:///a"}))
          golden(PromptArgument.new("p"), %({"name":"p"}))
          golden(PaginatedResult.new, "{}")
          golden(ServerCapabilities.new(prompts: ServerCapabilitiesPrompts.new, resources: ServerCapabilitiesResources.new, tools: ServerCapabilitiesTools.new), %({"prompts":{},"resources":{},"tools":{}}))
        end

        it "constructs stateful requests" do
          PaginatedRequestParams.new.cursor.should be_nil
          init = InitializeRequestParams.new(ClientCapabilities.new, Implementation.new("x", "1"), "2025-11-25")
          golden(InitializeRequest.new(init), %({"jsonrpc":"2.0","method":"initialize","params":{"capabilities":{},"clientInfo":{"name":"x","version":"1"},"protocolVersion":"2025-11-25"}}))
          golden(PingRequest.new, %({"jsonrpc":"2.0","method":"ping"}))
          golden(ListRootsRequest.new, %({"method":"roots/list"}))
          golden(PaginatedRequest.new("tools/list"), %({"jsonrpc":"2.0","method":"tools/list"}))
          golden(ListPromptsRequest.new(ListPromptsRequestParams.new), %({"jsonrpc":"2.0","method":"prompts/list","params":{}}))
          golden(ListToolsRequest.new(ListToolsRequestParams.new), %({"jsonrpc":"2.0","method":"tools/list","params":{}}))
          golden(ListResourcesRequest.new(ListResourcesRequestParams.new), %({"jsonrpc":"2.0","method":"resources/list","params":{}}))
          golden(ListResourceTemplatesRequest.new(ListResourceTemplatesRequestParams.new), %({"jsonrpc":"2.0","method":"resources/templates/list","params":{}}))
          golden(ReadResourceRequest.new(ReadResourceRequestParams.new(uri)), %({"jsonrpc":"2.0","method":"resources/read","params":{"uri":"file:///a"}}))
          golden(GetPromptRequest.new(GetPromptRequestParams.new("p")), %({"jsonrpc":"2.0","method":"prompts/get","params":{"name":"p"}}))
          golden(SetLevelRequest.new(SetLevelRequestParams.new(LoggingLevel::Info)), %({"jsonrpc":"2.0","method":"logging/setLevel","params":{"level":"info"}}))
          golden(SubscribeRequest.new(SubscribeRequestParams.new(uri)), %({"jsonrpc":"2.0","method":"resources/subscribe","params":{"uri":"file:///a"}}))
          golden(UnsubscribeRequest.new(UnsubscribeRequestParams.new(uri)), %({"jsonrpc":"2.0","method":"resources/unsubscribe","params":{"uri":"file:///a"}}))
          argument = CompleteRequestParamsArgument.new("q", "x")
          golden(CompleteRequest.new(CompleteRequestParams.new(argument, PromptReference.new("p"))), %({"jsonrpc":"2.0","method":"completion/complete","params":{"argument":{"name":"q","value":"x"},"ref":{"type":"ref/prompt","name":"p"}}}))
        end

        it "omits IDs from all nine original notification constructors" do
          InitializedNotification.new.responds_to?(:id).should be_false
          golden(InitializedNotification.new, %({"jsonrpc":"2.0","method":"notifications/initialized"}))
          golden(CancelledNotification.new(CancelledNotificationParams.new(id)), %({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":1}}))
          golden(LoggingMessageNotification.new(LoggingMessageNotificationParams.new(id, LoggingLevel::Info)), %({"jsonrpc":"2.0","method":"notifications/message","params":{"data":1,"level":"info"}}))
          golden(ProgressNotification.new(ProgressNotificationParams.new(0.0, "p")), %({"jsonrpc":"2.0","method":"notifications/progress","params":{"progressToken":"p","progress":0.0}}))
          golden(PromptListChangedNotification.new, %({"jsonrpc":"2.0","method":"notifications/prompts/list_changed"}))
          golden(ResourceListChangedNotification.new, %({"jsonrpc":"2.0","method":"notifications/resources/list_changed"}))
          golden(ResourceUpdatedNotification.new(ResourceUpdatedNotificationParams.new(uri)), %({"jsonrpc":"2.0","method":"notifications/resources/updated","params":{"uri":"file:///a"}}))
          golden(RootsListChangedNotification.new, %({"jsonrpc":"2.0","method":"notifications/roots/list_changed"}))
          golden(ToolListChangedNotification.new, %({"jsonrpc":"2.0","method":"notifications/tools/list_changed"}))
        end
      end

      context "just past the boundary" do
        it "rejects an invalid elicitation action" do
          expect_raises(ArgumentError, "ElicitResult action must be 'accept', 'decline', or 'cancel'") { ElicitResult.new("ignore") }
        end
      end
    end
  end
end
