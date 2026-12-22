require "./spec_helper"

private def check_unsigned(type : T.class, field : String, fields : String) forall T
  describe type do
    describe ".from_json" do
      it "preserves one unit in #{field}" do
        json = "{" + [%("#{field}":1), fields].reject(&.empty?).join(",") + "}"
        JSON.parse(type.from_json(json).to_json).should eq(JSON.parse(json))
      end

      context "at the boundary" do
        {0_u64, UInt64::MAX}.each do |duration|
          it "round-trips #{field} = #{duration}" do
            json = "{" + [%("#{field}":#{duration}), fields].reject(&.empty?).join(",") + "}"
            type.from_json(json).to_json.should contain(%("#{field}":#{duration}))
          end
        end
      end

      context "just past the boundary" do
        {"-1", "18446744073709551616", "0.5", %("1")}.each do |duration|
          it "rejects #{field} = #{duration}" do
            json = "{" + [%("#{field}":#{duration}), fields].reject(&.empty?).join(",") + "}"
            message = (type == MCProtocol::CacheableResult || type == MCProtocol::DiscoverResult || type == MCProtocol::CreateMessageRequestParams) ? "Can't read UInt64" : "Couldn't parse (UInt64 | Nil) from #{duration}"
            error = expect_raises(JSON::SerializableError, message) { type.from_json(json) }
            error.attribute.should eq(field)
          end
        end
      end
    end
  end
end

cache = %("resultType":"complete","cacheScope":"private")
check_unsigned(MCProtocol::CacheableResult, "ttlMs", cache)
check_unsigned(MCProtocol::DiscoverResult, "ttlMs", %(#{cache},"supportedVersions":[],"capabilities":{}))
check_unsigned(MCProtocol::ListToolsResult, "ttlMs", %("tools":[]))
check_unsigned(MCProtocol::ListPromptsResult, "ttlMs", %("prompts":[]))
check_unsigned(MCProtocol::ListResourcesResult, "ttlMs", %("resources":[]))
check_unsigned(MCProtocol::ListResourceTemplatesResult, "ttlMs", %("resourceTemplates":[]))
check_unsigned(MCProtocol::ReadResourceResult, "ttlMs", %("contents":[]))
check_unsigned(MCProtocol::TaskMetadata, "ttl", "")
task_fields = %("taskId":"t","createdAt":"a","lastUpdatedAt":"b","status":"working")
check_unsigned(MCProtocol::Task, "ttl", task_fields)
check_unsigned(MCProtocol::Task, "pollInterval", %(#{task_fields},"ttl":null))
check_unsigned(MCProtocol::GetTaskResult, "ttl", task_fields)
check_unsigned(MCProtocol::GetTaskResult, "pollInterval", %(#{task_fields},"ttl":null))
check_unsigned(MCProtocol::CancelTaskResult, "ttl", task_fields)
check_unsigned(MCProtocol::CancelTaskResult, "pollInterval", %(#{task_fields},"ttl":null))
check_unsigned(MCProtocol::TaskStatusNotificationParams, "ttl", task_fields)
check_unsigned(MCProtocol::TaskStatusNotificationParams, "pollInterval", %(#{task_fields},"ttl":null))

describe "Task capabilities" do
  describe ".from_json" do
    it "distinguishes absent task support from an empty declaration" do
      MCProtocol::ClientCapabilities.from_json("{}").tasks.should be_nil
      MCProtocol::ServerCapabilities.from_json(%({"tasks":{}})).tasks.should_not be_nil
    end

    context "at the boundary" do
      it "preserves task marker options" do
        json = %({"tasks":{"list":{"vendor":true}}})
        JSON.parse(MCProtocol::ClientCapabilities.from_json(json).to_json).should eq(JSON.parse(json))
      end

      it "round-trips client task operations" do
        marker = MCProtocol::TaskCapability.new
        requests = MCProtocol::ClientTaskRequests.new(MCProtocol::SamplingTaskRequests.new(marker), MCProtocol::ElicitationTaskRequests.new(marker))
        client = MCProtocol::ClientCapabilities.new(tasks: MCProtocol::ClientCapabilitiesTasks.new(marker, marker, requests))
        json = %({"tasks":{"list":{},"cancel":{},"requests":{"sampling":{"createMessage":{}},"elicitation":{"create":{}}}}})
        JSON.parse(client.to_json).should eq(JSON.parse(json))
        JSON.parse(MCProtocol::ClientCapabilities.from_json(json).to_json).should eq(JSON.parse(json))
      end

      it "round-trips server task operations" do
        marker = MCProtocol::TaskCapability.new
        requests = MCProtocol::ServerTaskRequests.new(MCProtocol::ToolsTaskRequests.new(marker))
        server = MCProtocol::ServerCapabilities.new(tasks: MCProtocol::ServerCapabilitiesTasks.new(marker, marker, requests))
        json = %({"tasks":{"list":{},"cancel":{},"requests":{"tools":{"call":{}}}}})
        JSON.parse(server.to_json).should eq(JSON.parse(json))
        JSON.parse(MCProtocol::ServerCapabilities.from_json(json).to_json).should eq(JSON.parse(json))
      end
    end

    context "just past the boundary" do
      {"list", "cancel", "requests"}.each do |key|
        it "requires an object for #{key}" do
          json = %({"tasks":{"#{key}":true}})
          expect_raises(JSON::SerializableError, "##{key}") { MCProtocol::ClientCapabilities.from_json(json) }
          expect_raises(JSON::SerializableError, "##{key}") { MCProtocol::ServerCapabilities.from_json(json) }
        end
      end
    end
  end
end

check_unsigned(MCProtocol::StringSchema, "minLength", %("type":"string"))
check_unsigned(MCProtocol::StringSchema, "maxLength", %("type":"string"))
check_unsigned(MCProtocol::MultiSelectEnumSchema, "minItems", %("type":"array","items":{"type":"string","enum":[]}))
check_unsigned(MCProtocol::MultiSelectEnumSchema, "maxItems", %("type":"array","items":{"type":"string","enum":[]}))
check_unsigned(MCProtocol::ResourceLink, "size", %("name":"x","type":"resource_link","uri":"file:///a"))
check_unsigned(MCProtocol::Resource, "size", %("name":"x","uri":"file:///a"))
check_unsigned(MCProtocol::CompleteResultCompletion, "total", %("values":[]))
check_unsigned(MCProtocol::CreateMessageRequestParams, "maxTokens", %("messages":[]))
