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
