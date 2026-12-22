require "./spec_helper"

private def check_duration(type : T.class, field : String, fields : String) forall T
  describe type do
    describe ".from_json" do
      it "preserves one millisecond in #{field}" do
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
            message = type == MCProtocol::CacheableResult ? "Can't read UInt64" : "Couldn't parse (UInt64 | Nil) from #{duration}"
            error = expect_raises(JSON::SerializableError, message) { type.from_json(json) }
            error.attribute.should eq(field)
          end
        end
      end
    end
  end
end

cache = %("resultType":"complete","cacheScope":"private")
check_duration(MCProtocol::CacheableResult, "ttlMs", cache)
check_duration(MCProtocol::DiscoverResult, "ttlMs", %(#{cache},"supportedVersions":[],"capabilities":{}))
check_duration(MCProtocol::ListToolsResult, "ttlMs", %("tools":[]))
check_duration(MCProtocol::ListPromptsResult, "ttlMs", %("prompts":[]))
check_duration(MCProtocol::ListResourcesResult, "ttlMs", %("resources":[]))
check_duration(MCProtocol::ListResourceTemplatesResult, "ttlMs", %("resourceTemplates":[]))
check_duration(MCProtocol::ReadResourceResult, "ttlMs", %("contents":[]))
check_duration(MCProtocol::TaskMetadata, "ttl", "")
task_fields = %("taskId":"t","createdAt":"a","lastUpdatedAt":"b","status":"working")
check_duration(MCProtocol::Task, "ttl", task_fields)
check_duration(MCProtocol::Task, "pollInterval", %(#{task_fields},"ttl":null))
check_duration(MCProtocol::GetTaskResult, "ttl", task_fields)
check_duration(MCProtocol::GetTaskResult, "pollInterval", %(#{task_fields},"ttl":null))
check_duration(MCProtocol::CancelTaskResult, "ttl", task_fields)
check_duration(MCProtocol::CancelTaskResult, "pollInterval", %(#{task_fields},"ttl":null))
check_duration(MCProtocol::TaskStatusNotificationParams, "ttl", task_fields)
check_duration(MCProtocol::TaskStatusNotificationParams, "pollInterval", %(#{task_fields},"ttl":null))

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
