require "./spec_helper"

describe "Published wire literals" do
  describe ".from_json" do
    it "keeps all supported elicitation schema branches inside a form" do
      fields = [
        %({"type":"boolean","default":false}),
        %({"type":"integer","minimum":-1,"maximum":10}),
        %({"type":"number","minimum":0.5,"default":1.2}),
        %({"type":"string","format":"uri"}),
        %({"type":"string","enum":["a"],"enumNames":["A"]}),
        %({"type":"string","oneOf":[{"const":"a","title":"A"}]}),
        %({"type":"array","items":{"type":"string","enum":["a"]},"minItems":0,"maxItems":1}),
        %({"type":"array","items":{"anyOf":[{"const":"a","title":"A"}]},"default":["a"]}),
      ]
      fields.each do |field|
        json = %({"mode":"form","message":"go","requestedSchema":{"type":"object","properties":{"x":#{field}}}})
        JSON.parse(MCProtocol::ElicitRequestFormParams.from_json(json).to_json).should eq(JSON.parse(json))
      end
    end

    context "at the boundary" do
      it "keeps a protocol ID at either signed integer limit" do
        {Int64::MIN, Int64::MAX}.each do |id|
          json = %({"jsonrpc":"2.0","id":#{id},"result":{"tools":[]}})
          JSON.parse(MCProtocol::ListToolsResultResponse.from_json(json).to_json).should eq(JSON.parse(json))
        end
      end
    end

    context "just past the boundary" do
      it "rejects an unknown JSON-RPC version" do
        expect_raises(JSON::SerializableError, "expected jsonrpc \"2.0\", got \"2.1\"") do
          MCProtocol::SubscriptionsListenRequest.from_json(%({"method":"subscriptions/listen","id":1,"jsonrpc":"2.1","params":{"notifications":{}}}))
        end
      end

      it "rejects fractional and boolean request ids" do
        {"1.5", "true"}.each do |id|
          expect_raises(JSON::SerializableError, "expected string or integer request id") do
            MCProtocol::ListToolsResultResponse.from_json(%({"jsonrpc":"2.0","id":#{id},"result":{"tools":[]}}))
          end
        end
      end

      it "rejects the wrong code on all standard errors" do
        {MCProtocol::Errors::InternalError, MCProtocol::Errors::InvalidParamsError, MCProtocol::Errors::InvalidRequestError, MCProtocol::Errors::MethodNotFoundError, MCProtocol::Errors::ParseError}.each do |type|
          expect_raises(JSON::SerializableError, "got 0") { type.from_json(%({"code":0,"message":"bad"})) }
          expect_raises(JSON::SerializableError, "Missing JSON attribute: code") { type.from_json(%({"message":"bad"})) }
        end
        expect_raises(JSON::SerializableError, "expected code -32020, got 0") do
          MCProtocol::Errors::HeaderMismatchError.from_json(%({"jsonrpc":"2.0","error":{"code":0,"message":"bad"}}))
        end
      end
    end
  end
end

describe MCProtocol::NumberSchema do
  describe "#after_initialize" do
    it "keeps a fractional bound" do
      MCProtocol::NumberSchema.from_json(%({"type":"number","minimum":0.25})).minimum.should eq(0.25)
    end

    context "at the boundary" do
      it "allows a negative integer" do
        MCProtocol::NumberSchema.from_json(%({"type":"integer","maximum":-1})).maximum.should eq(-1)
      end
    end

    context "just past the boundary" do
      it "rejects a string discriminator" do
        expect_raises(JSON::SerializableError, %(expected number or integer, got "string")) do
          MCProtocol::NumberSchema.from_json(%({"type":"string"}))
        end
      end
    end
  end
end

describe MCProtocol::CompleteResultCompletion do
  describe "#after_initialize" do
    it "accepts a single suggestion" do
      MCProtocol::CompleteResultCompletion.from_json(%({"values":["a"]})).values.should eq(["a"])
    end

    context "at the boundary" do
      it "allows exactly 100 suggestions" do
        values = Array.new(100, "x")
        MCProtocol::CompleteResultCompletion.from_json(%({"values":#{values.to_json}})).values.should eq(values)
      end
    end

    context "just past the boundary" do
      it "refuses a 101st suggestion" do
        values = Array.new(101, "x")
        expect_raises(JSON::SerializableError, "expected at most 100 completion values") do
          MCProtocol::CompleteResultCompletion.from_json(%({"values":#{values.to_json}}))
        end
      end
    end
  end
end

describe "Annotation priority" do
  describe "#after_initialize" do
    it "preserves a fractional priority" do
      MCProtocol::AudioContentAnnotations.from_json(%({"priority":0.5})).priority.should eq(0.5)
    end

    context "at the boundary" do
      it "accepts both endpoints" do
        MCProtocol::AnnotatedAnnotations.from_json(%({"priority":0})).priority.should eq(0)
        MCProtocol::ResourceAnnotations.from_json(%({"priority":1})).priority.should eq(1)
      end
    end

    context "just past the boundary" do
      it "rejects the adjacent floats outside the range" do
        {0.0.prev_float, 1.0.next_float}.each do |priority|
          expect_raises(JSON::SerializableError, "expected priority between 0 and 1") do
            MCProtocol::ImageContentAnnotations.from_json(%({"priority":#{priority}}))
          end
        end
      end
    end
  end
end
