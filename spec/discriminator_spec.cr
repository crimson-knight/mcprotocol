require "./spec_helper"

private def check_tag(type : T.class, field : String, valid : String, fields : String, invalid : String = "other") forall T
  describe type do
    describe "#after_initialize" do
      it "keeps #{field} through a second decoding" do
        json = %({"#{field}":"#{valid}",#{fields}})
        first = type.from_json(json)
        type.from_json(first.to_json).to_json.should eq(first.to_json)
      end

      context "at the boundary" do
        it "accepts #{field} #{valid}" do
          json = %({"#{field}":"#{valid}",#{fields}})
          JSON.parse(type.from_json(json).to_json)[field].should eq(valid)
        end
      end

      context "just past the boundary" do
        it "refuses #{field} #{invalid}" do
          json = %({"#{field}":"#{invalid}",#{fields}})
          message = "expected #{field} #{valid.inspect}, got #{invalid.inspect}"
          error = expect_raises(JSON::SerializableError, message) { type.from_json(json) }
          error.message.to_s.lines.first.should eq(message)
        end
      end
    end
  end
end

check_tag(MCProtocol::ImageContent, "type", "image", %("data":"AA","mimeType":"audio/wav"), "audio")
check_tag(MCProtocol::AudioContent, "type", "audio", %("data":"AA","mimeType":"image/png"), "image")
check_tag(MCProtocol::TextContent, "type", "text", %("text":"x"))
check_tag(MCProtocol::ResourceLink, "type", "resource_link", %("name":"x","uri":"file:///a"))
check_tag(MCProtocol::EmbeddedResource, "type", "resource", %("resource":{"uri":"file:///a","text":"x"}))
check_tag(MCProtocol::ToolUseContent, "type", "tool_use", %("id":"1","name":"x","input":{}))
check_tag(MCProtocol::ToolResultContent, "type", "tool_result", %("toolUseId":"1","content":[]))
check_tag(MCProtocol::ElicitRequestURLParams, "mode", "url", %("message":"go","url":"https://example.org"), "form")
check_tag(MCProtocol::ElicitRequestFormParams, "mode", "form", %("message":"go","requestedSchema":{"type":"object","properties":{}}), "url")
check_tag(MCProtocol::ElicitRequest, "method", "elicitation/create", %("params":{"mode":"url","message":"go","url":"https://example.org"}))
check_tag(MCProtocol::ListRootsRequest, "method", "roots/list", %("params":{}))
check_tag(MCProtocol::CreateMessageRequest, "method", "sampling/createMessage", %("params":{"maxTokens":1,"messages":[]}))
check_tag(MCProtocol::DiscoverRequest, "method", "server/discover", %("id":1,"jsonrpc":"2.0","params":{}))
check_tag(MCProtocol::SubscriptionsListenRequest, "method", "subscriptions/listen", %("id":1,"jsonrpc":"2.0","params":{"notifications":{}}))
check_tag(MCProtocol::InputRequiredResult, "resultType", "input_required", %("requestState":"x"), "complete")
check_tag(MCProtocol::GetTaskRequest, "method", "tasks/get", %("id":1,"jsonrpc":"2.0","params":{"taskId":"t"}))
check_tag(MCProtocol::GetTaskPayloadRequest, "method", "tasks/result", %("id":1,"jsonrpc":"2.0","params":{"taskId":"t"}))
check_tag(MCProtocol::CancelTaskRequest, "method", "tasks/cancel", %("id":1,"jsonrpc":"2.0","params":{"taskId":"t"}))
check_tag(MCProtocol::ListTasksRequest, "method", "tasks/list", %("id":1,"jsonrpc":"2.0"))
check_tag(MCProtocol::ElicitationCompleteNotification, "method", "notifications/elicitation/complete", %("jsonrpc":"2.0","params":{"elicitationId":"e"}))
check_tag(MCProtocol::SubscriptionsAcknowledgedNotification, "method", "notifications/subscriptions/acknowledged", %("jsonrpc":"2.0","params":{"notifications":{}}))
check_tag(MCProtocol::TaskStatusNotification, "method", "notifications/tasks/status", %("jsonrpc":"2.0","params":{"taskId":"t","createdAt":"a","lastUpdatedAt":"b","status":"working","ttl":null}))

private def check_choice(type : T.class, field : String, choices : Array(String), fields : String = "") forall T
  describe type do
    describe "#after_initialize" do
      it "accepts #{choices.first}" do
        json = %({#{fields}"#{field}":"#{choices.first}"})
        JSON.parse(type.from_json(json).to_json)[field].should eq(choices.first)
      end

      context "at the boundary" do
        choices[1..].each do |choice|
          it "accepts #{choice}" do
            json = %({#{fields}"#{field}":"#{choice}"})
            JSON.parse(type.from_json(json).to_json)[field].should eq(choice)
          end
        end
      end

      context "just past the boundary" do
        it "rejects an unknown #{field}" do
          json = %({#{fields}"#{field}":"other"})
          expect_raises(JSON::SerializableError, %(invalid #{field}: "other")) { type.from_json(json) }
        end
      end
    end
  end
end

check_choice(MCProtocol::Icon, "theme", %w(light dark), %("src":"https://example.org",))
check_choice(MCProtocol::ToolChoice, "mode", %w(auto none required))
check_choice(MCProtocol::ToolExecution, "taskSupport", %w(forbidden optional required))
check_choice(MCProtocol::ElicitResult, "action", %w(accept cancel decline))
check_choice(MCProtocol::CacheableResult, "cacheScope", %w(public private), %("ttlMs":0,"resultType":"complete",))
check_choice(MCProtocol::DiscoverResult, "cacheScope", %w(public private), %("ttlMs":0,"resultType":"complete","supportedVersions":[],"capabilities":{},))
check_choice(MCProtocol::ListToolsResult, "cacheScope", %w(public private), %("tools":[],))
check_choice(MCProtocol::ListPromptsResult, "cacheScope", %w(public private), %("prompts":[],))
check_choice(MCProtocol::ListResourcesResult, "cacheScope", %w(public private), %("resources":[],))
check_choice(MCProtocol::ListResourceTemplatesResult, "cacheScope", %w(public private), %("resourceTemplates":[],))
check_choice(MCProtocol::ReadResourceResult, "cacheScope", %w(public private), %("contents":[],))
check_tag(MCProtocol::BooleanSchema, "type", "boolean", %("default":false))
check_tag(MCProtocol::StringSchema, "type", "string", %("format":"email"))
check_tag(MCProtocol::EnumSchema, "type", "string", %("enum":[]))
check_tag(MCProtocol::TitledSingleSelectEnumSchema, "type", "string", %("oneOf":[]))
check_tag(MCProtocol::MultiSelectEnumSchema, "type", "array", %("items":{"anyOf":[]}))
check_tag(MCProtocol::ToolInputSchema, "type", "object", %("properties":{}))
check_tag(MCProtocol::ElicitRequestSchema, "type", "object", %("properties":{}))
check_tag(MCProtocol::PromptReference, "type", "ref/prompt", %("name":"x"))
check_tag(MCProtocol::ResourceTemplateReference, "type", "ref/resource", %("uri":"file:///a"))
check_choice(MCProtocol::StringSchema, "format", %w(date date-time email uri), %("type":"string",))
