require "./spec_helper"

private def check_fields(type : T.class, json : String, required : Array(String), optional : Array(String) = [] of String) forall T
  describe type do
    describe ".from_json" do
      it "round-trips a complete #{type} payload" do
        JSON.parse(type.from_json(json).to_json).should eq(JSON.parse(json))
      end

      context "at the boundary" do
        it "accepts only required fields" do
          fields = JSON.parse(json).as_h.select(required)
          type.from_json(fields.to_json).should be_a(T)
        end
      end

      context "just past the boundary" do
        required.each do |key|
          it "rejects only #{key} missing" do
            fields = JSON.parse(json).as_h
            fields.delete(key)
            expect_raises(JSON::SerializableError, "Missing JSON attribute: #{key}") do
              type.from_json(fields.to_json)
            end
          end

          if JSON.parse(json).as_h[key]?.try(&.as_a?)
            it "rejects null for required array #{key}" do
              fields = JSON.parse(json).as_h
              fields[key] = JSON::Any.new(nil)
              error = expect_raises(JSON::SerializableError, "Expected BeginArray but was Null") do
                type.from_json(fields.to_json)
              end
              error.attribute.should eq(key)
            end
          end
        end
        optional.each do |key|
          it "rejects only #{key} mistyped" do
            fields = JSON.parse(json).as_h
            fields[key] = JSON::Any.new(1.5)
            expect_raises(JSON::SerializableError, "##{key}") { type.from_json(fields.to_json) }
          end
        end
      end
    end
  end
end

check_fields(MCProtocol::DiscoverResult,
  %({"resultType":"complete","capabilities":{},"supportedVersions":[],"cacheScope":"private","ttlMs":0,"instructions":"hi","_meta":{}}),
  %w(resultType capabilities supportedVersions cacheScope ttlMs), %w(instructions _meta))
check_fields(MCProtocol::RequestMetaObject,
  %({"io.modelcontextprotocol/clientCapabilities":{},"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientInfo":{"name":"x","version":"1"},"io.modelcontextprotocol/logLevel":"info","progressToken":"x"}),
  %w(io.modelcontextprotocol/clientCapabilities io.modelcontextprotocol/protocolVersion),
  %w(io.modelcontextprotocol/clientInfo io.modelcontextprotocol/logLevel progressToken))
check_fields(MCProtocol::Task,
  %({"taskId":"t","status":"input_required","createdAt":"a","lastUpdatedAt":"b","ttl":null,"pollInterval":0,"statusMessage":"wait"}),
  %w(taskId status createdAt lastUpdatedAt ttl), %w(pollInterval statusMessage))
check_fields(MCProtocol::ToolUseContent,
  %({"type":"tool_use","name":"search","id":"1","input":{},"_meta":{}}), %w(type name id input), %w(_meta))
check_fields(MCProtocol::ToolResultContent,
  %({"type":"tool_result","toolUseId":"1","content":[],"isError":false,"structuredContent":false,"_meta":{}}),
  %w(type toolUseId content), %w(isError _meta))
check_fields(MCProtocol::SubscriptionsListenRequest,
  %({"jsonrpc":"2.0","id":1,"method":"subscriptions/listen","params":{"notifications":{}}}), %w(jsonrpc id method params))
check_fields(MCProtocol::SubscriptionsListenResult,
  %({"resultType":"complete","_meta":{"io.modelcontextprotocol/subscriptionId":"sub"}}), %w(resultType _meta))
check_fields(MCProtocol::SubscriptionsListenResultMetaObject,
  %({"io.modelcontextprotocol/subscriptionId":0}), %w(io.modelcontextprotocol/subscriptionId))
check_fields(MCProtocol::ElicitRequestFormParams,
  %({"message":"go","requestedSchema":{"type":"object","properties":{}},"mode":"form","task":{},"_meta":{}}),
  %w(message requestedSchema), %w(mode task _meta))
check_fields(MCProtocol::ElicitRequestURLParams,
  %({"message":"go","mode":"url","url":"https://example.org","elicitationId":"x","task":{},"_meta":{}}),
  %w(message mode url), %w(elicitationId task _meta))
check_fields(MCProtocol::CacheableResult, %({"ttlMs":0,"cacheScope":"public","resultType":"complete"}), %w(ttlMs cacheScope resultType))
check_fields(MCProtocol::InputRequiredResult, %({"resultType":"input_required","requestState":"retry","inputRequests":{}}), %w(resultType), %w(requestState inputRequests))
check_fields(MCProtocol::DiscoverRequest,
  %({"id":"a","jsonrpc":"2.0","method":"server/discover","params":{}}), %w(id jsonrpc method params))
check_fields(MCProtocol::SubscriptionsListenRequestParams, %({"notifications":{}}), %w(notifications))
check_fields(MCProtocol::SubscriptionsAcknowledgedNotificationParams, %({"notifications":{}}), %w(notifications))

task_json = %({"taskId":"t","createdAt":"a","lastUpdatedAt":"b","status":"completed","ttl":null})
task_keys = %w(taskId status createdAt lastUpdatedAt ttl)
check_fields(MCProtocol::TaskStatusNotificationParams, task_json, task_keys)
check_fields(MCProtocol::GetTaskResult, task_json, task_keys)
check_fields(MCProtocol::CancelTaskResult, task_json, task_keys)
check_fields(MCProtocol::CreateTaskResult, %({"task":#{task_json}}), %w(task))
check_fields(MCProtocol::ListTasksResult, %({"tasks":[],"nextCursor":"x"}), %w(tasks), %w(nextCursor))
check_fields(MCProtocol::AudioContent, %({"data":"AA","mimeType":"audio/wav","type":"audio"}), %w(data mimeType type))
check_fields(MCProtocol::Icon, %({"src":"file:///a","theme":"dark","sizes":[],"mimeType":"image/png"}), %w(src), %w(theme sizes mimeType))
check_fields(MCProtocol::GetTaskRequest, %({"id":1,"jsonrpc":"2.0","method":"tasks/get","params":{"taskId":"t"}}), %w(id jsonrpc method params))
check_fields(MCProtocol::GetTaskPayloadRequest, %({"id":1,"jsonrpc":"2.0","method":"tasks/result","params":{"taskId":"t"}}), %w(id jsonrpc method params))
check_fields(MCProtocol::CancelTaskRequest, %({"id":1,"jsonrpc":"2.0","method":"tasks/cancel","params":{"taskId":"t"}}), %w(id jsonrpc method params))
check_fields(MCProtocol::ListTasksRequest, %({"id":1,"jsonrpc":"2.0","method":"tasks/list"}), %w(id jsonrpc method))
check_fields(MCProtocol::ElicitationCompleteNotification, %({"jsonrpc":"2.0","method":"notifications/elicitation/complete","params":{"elicitationId":"e"}}), %w(jsonrpc method params))
check_fields(MCProtocol::TaskStatusNotification, %({"jsonrpc":"2.0","method":"notifications/tasks/status","params":#{task_json}}), %w(jsonrpc method params))
check_fields(MCProtocol::SubscriptionsAcknowledgedNotification, %({"jsonrpc":"2.0","method":"notifications/subscriptions/acknowledged","params":{"notifications":{}}}), %w(jsonrpc method params))
