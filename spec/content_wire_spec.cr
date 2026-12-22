require "./spec_helper"

describe MCProtocol::ElicitRequest do
  describe ".from_json" do
    it "retains the 2025 correlation id" do
      json = %({"jsonrpc":"2.0","id":1,"method":"elicitation/create","params":{"mode":"url","url":"https://example.org","message":"go","elicitationId":"a"}})
      JSON.parse(MCProtocol::ElicitRequest.from_json(json).to_json).should eq(JSON.parse(json))
    end

    context "at the boundary" do
      { {MCProtocol::ElicitRequestURLParams, %("mode":"url","url":"https://example.org")}, {MCProtocol::ElicitRequestFormParams, %("mode":"form","requestedSchema":{"type":"object","properties":{}})}, {MCProtocol::ElicitRequestParams, %("requestedSchema":{"type":"object","properties":{}})} }.each do |type, fields|
        it "round-trips #{type} directly and within a retry" do
          json = %({"method":"elicitation/create","params":{"message":"Continue?",#{fields}}})
          request = MCProtocol::ElicitRequest.from_json(json)
          request.params.class.should eq(type)
          JSON.parse(request.to_json).should eq(JSON.parse(json))
          retry_json = %({"resultType":"input_required","inputRequests":{"confirm":#{json}}})
          JSON.parse(MCProtocol::InputRequiredResult.from_json(retry_json).to_json).should eq(JSON.parse(retry_json))
        end
      end
    end

    context "just past the boundary" do
      {
        %("mode":"other","requestedSchema":{"type":"object","properties":{}}) => "expected mode \"url\" or \"form\", got \"other\"",
        %("mode":"url","requestedSchema":{"type":"object","properties":{}})   => "Missing JSON attribute: url",
        %("mode":"form","url":"https://example.org")                          => "Missing JSON attribute: requestedSchema",
        %("url":"https://example.org")                                        => "Missing JSON attribute: requestedSchema",
      }.each do |fields, message|
        it "rejects #{fields}" do
          json = %({"method":"elicitation/create","params":{"message":"Continue?",#{fields}}})
          expect_raises(JSON::SerializableError, message) { MCProtocol::ElicitRequest.from_json(json) }
        end
      end
    end
  end
end

describe "Sampling content" do
  describe ".from_json" do
    it "keeps omitted structured output absent" do
      json = %({"type":"tool_result","toolUseId":"1","content":[]})
      JSON.parse(MCProtocol::ToolResultContent.from_json(json).to_json).should eq(JSON.parse(json))
    end

    context "at the boundary" do
      it "accepts an empty collection of blocks" do
        MCProtocol::SamplingMessage.from_json(%({"role":"user","content":[]})).content.should eq([] of MCProtocol::SamplingMessageContentBlock)
      end
    end

    context "just past the boundary" do
      it "requires a block or an array" do
        expect_raises(JSON::SerializableError, "#content") do
          MCProtocol::SamplingMessage.from_json(%({"role":"user","content":1}))
        end
      end
    end

    text = %({"type":"text","text":"search"})
    use = %({"type":"tool_use","id":"1","name":"search","input":{}})
    {text, "[#{text},#{use}]", "[#{use},#{use.sub("1", "2")}]", "[]"}.each do |content|
      it "round-trips #{content} on a message and a result" do
        message = %({"role":"assistant","content":#{content}})
        result = %({"model":"m","role":"assistant","content":#{content}})
        JSON.parse(MCProtocol::SamplingMessage.from_json(message).to_json).should eq(JSON.parse(message))
        JSON.parse(MCProtocol::CreateMessageResult.from_json(result).to_json).should eq(JSON.parse(result))
      end
    end
    {"{}", "[1]", %("x"), "1.5", "false", "null"}.each do |value|
      it "preserves structuredContent #{value}" do
        json = %({"type":"tool_result","toolUseId":"1","content":[],"structuredContent":#{value}})
        JSON.parse(MCProtocol::ToolResultContent.from_json(json).to_json).should eq(JSON.parse(json))
      end
    end
  end
end

describe MCProtocol::ContentBlock do
  describe ".from_json" do
    it "selects audio when the media shape also fits an image" do
      MCProtocol::ContentBlock.from_json(%({"type":"audio","data":"AA","mimeType":"audio/wav"})).should be_a(MCProtocol::AudioContent)
    end

    context "at the boundary" do
      it "accepts empty text" do
        MCProtocol::ContentBlock.from_json(%({"type":"text","text":""})).should be_a(MCProtocol::TextContent)
      end
    end

    context "just past the boundary" do
      it "rejects video even with valid image fields" do
        json = %({"type":"video","data":"AA","mimeType":"video/mp4"})
        expect_raises(JSON::ParseException, "Couldn't parse #{MCProtocol::ContentBlock} from #{json}") do
          MCProtocol::ContentBlock.from_json(json)
        end
      end
    end
  end
end
