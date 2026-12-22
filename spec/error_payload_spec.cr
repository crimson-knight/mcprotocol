require "./spec_helper"

private def check_error(type : T.class, code : Int32, data : String, required : Array(String)) forall T
  describe type do
    describe ".from_json" do
      it "retains a string request id and the exact payload" do
        json = %({"jsonrpc":"2.0","id":"r","error":{"code":#{code},"message":"bad","data":#{data}}})
        JSON.parse(type.from_json(json).to_json).should eq(JSON.parse(json))
      end

      context "at the boundary" do
        it "round-trips required data with no request id" do
          json = %({"jsonrpc":"2.0","error":{"code":#{code},"message":"bad","data":#{data}}})
          JSON.parse(type.from_json(json).to_json).should eq(JSON.parse(json))
        end
      end

      context "just past the boundary" do
        (required + ["data", "code", "message"]).each do |key|
          it "refuses a missing #{key}" do
            error = JSON.parse(%({"code":#{code},"message":"bad","data":#{data}}))
            target = required.includes?(key) ? error["data"] : error
            target.as_h.delete(key)
            json = %({"jsonrpc":"2.0","error":#{error.to_json}})
            expect_raises(JSON::SerializableError, "Missing JSON attribute: #{key}") { type.from_json(json) }
          end
        end

        it "rejects the adjacent code" do
          json = %({"jsonrpc":"2.0","error":{"code":#{code + 1},"message":"bad","data":#{data}}})
          expect_raises(JSON::SerializableError, "expected code #{code}, got #{code + 1}") { type.from_json(json) }
        end
      end
    end
  end
end

check_error(MCProtocol::Errors::UnsupportedProtocolVersionError, -32022, %({"requested":"x","supported":["y"]}), %w(requested supported))
check_error(MCProtocol::Errors::MissingRequiredClientCapabilityError, -32021, %({"requiredCapabilities":{"roots":{}}}), %w(requiredCapabilities))
check_error(MCProtocol::URLElicitationRequiredError, -32042, %({"extra":1,"elicitations":[{"elicitationId":"1","mode":"url","url":"https://example.org","message":"go"}]}), %w(elicitations))

describe MCProtocol::Errors do
  describe ".build" do
    it "allows a header mismatch without a request id" do
      response = MCProtocol::Errors::HeaderMismatchError.build("bad")
      JSON.parse(response.to_json).should eq(JSON.parse(%({"jsonrpc":"2.0","error":{"code":-32020,"message":"bad"}})))
    end

    context "at the boundary" do
      it "builds an unsupported version error" do
        data = MCProtocol::Errors::UnsupportedProtocolVersionData.new("x", ["y"])
        response = MCProtocol::Errors::UnsupportedProtocolVersionError.build("bad", data)
        JSON.parse(response.to_json).should eq(JSON.parse(%({"jsonrpc":"2.0","error":{"code":-32022,"message":"bad","data":{"requested":"x","supported":["y"]}}})))
      end

      it "builds a missing capability error" do
        data = MCProtocol::Errors::MissingRequiredClientCapabilityData.new(MCProtocol::ClientCapabilities.new)
        response = MCProtocol::Errors::MissingRequiredClientCapabilityError.build("bad", data)
        JSON.parse(response.to_json).should eq(JSON.parse(%({"jsonrpc":"2.0","error":{"code":-32021,"message":"bad","data":{"requiredCapabilities":{}}}})))
      end

      it "builds a URL error with a correlation id" do
        params = MCProtocol::ElicitRequestURLParams.new("go", "https://example.org", "1")
        data = MCProtocol::URLElicitationRequiredData.new([params])
        response = MCProtocol::URLElicitationRequiredError.build("go", data)
        JSON.parse(response.to_json).should eq(JSON.parse(%({"jsonrpc":"2.0","error":{"code":-32042,"message":"go","data":{"elicitations":[{"mode":"url","message":"go","url":"https://example.org","elicitationId":"1"}]}}})))
      end

      it "round-trips a header mismatch with optional data" do
        response = MCProtocol::Errors::HeaderMismatchError.build("bad", JSON::Any.new("a"), JSON::Any.new(false))
        json = %({"jsonrpc":"2.0","id":"a","error":{"code":-32020,"message":"bad","data":false}})
        JSON.parse(response.to_json).should eq(JSON.parse(json))
        JSON.parse(MCProtocol::Errors::HeaderMismatchError.from_json(json).to_json).should eq(JSON.parse(json))
      end
    end

    context "just past the boundary" do
      it "requires an elicitationId in a 2025 URL error" do
        params = MCProtocol::ElicitRequestURLParams.new("go", "https://example.org")
        expect_raises(JSON::SerializableError, "Missing JSON attribute: elicitationId") do
          MCProtocol::URLElicitationRequiredData.new([params])
        end
      end
    end
  end
end
