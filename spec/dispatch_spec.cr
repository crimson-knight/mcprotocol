require "./spec_helper"

describe MCProtocol do
  describe ".negotiate_protocol_version" do
    it "uses local order for a peer list" do
      MCProtocol.negotiate_protocol_version(["2025-06-18", "2026-07-28"]).should eq("2026-07-28")
    end

    context "at the boundary" do
      it "accepts nil and the oldest supported revision" do
        MCProtocol.negotiate_protocol_version(nil).should eq("2026-07-28")
        MCProtocol.negotiate_protocol_version("2025-06-18").should eq("2025-06-18")
        MCProtocol.negotiate_protocol_version(["2025-06-18"]).should eq("2025-06-18")
      end
    end

    context "just past the boundary" do
      {"", "2025-03-26"}.each do |version|
        it "refuses #{version.inspect}" do
          error = expect_raises(MCProtocol::UnsupportedProtocolVersionError) { MCProtocol.negotiate_protocol_version(version) }
          error.message.should eq("Unsupported protocol version: #{version}. Supported versions: 2026-07-28, 2025-11-25, 2025-06-18")
        end
      end

      { {[] of String, ["2025-06-18"]}, {["2025-06-18"], [] of String}, {[""], ["2025-06-18"]}, {["2025-03-26"], ["2025-06-18"]} }.each do |pair|
        it "refuses disjoint lists #{pair}" do
          offered, supported = pair
          error = expect_raises(MCProtocol::UnsupportedProtocolVersionError) { MCProtocol.negotiate_protocol_version(offered, supported) }
          error.message.should eq("No mutually supported protocol version. Peer offered: #{offered.join(", ")}. Supported versions: #{supported.join(", ")}")
        end
      end
    end
  end

  describe ".method_available?" do
    it "matches every method constant in the four checked-in schemas" do
      MCProtocol::KNOWN_PROTOCOL_VERSIONS.each do |version|
        tag = version.tr("-", "_")
        schema = JSON.parse(File.read(File.expand_path("../mcp_protocol_versions/#{tag}/#{tag}_schema.json", __DIR__)))
        definitions = schema["$defs"]? || schema["definitions"]
        methods = definitions.as_h.values.compact_map { |item| item.dig?("properties", "method", "const").try(&.as_s) }.to_set
        MCProtocol::METHODS_BY_PROTOCOL_VERSION[version].should eq(methods)
      end
    end

    context "at the boundary" do
      it "recognizes legacy ping and modern discovery" do
        MCProtocol.method_available?("ping", "2025-03-26").should be_true
        MCProtocol.method_available?("server/discover").should be_true
      end
    end

    context "just past the boundary" do
      it "rejects blank and unknown inputs" do
        MCProtocol.method_available?("").should be_false
        MCProtocol.method_available?("tools/list", "").should be_false
        MCProtocol.method_available?("tools/list", "2099-01-01").should be_false
        MCProtocol.method_available?("ping").should be_false
      end
    end
  end

  describe ".feature_available?" do
    it "supports stateless requests by default" do
      MCProtocol.feature_available?("stateless").should be_true
    end

    context "at the boundary" do
      it "includes only the versions that introduced each feature" do
        MCProtocol.feature_available?("basic_protocol", "2025-03-26").should be_true
        MCProtocol.feature_available?("elicitation", "2025-06-18").should be_true
        MCProtocol.feature_available?("tasks", "2025-11-25").should be_true
        MCProtocol.feature_available?("server_discover", "2026-07-28").should be_true
      end
    end

    context "just past the boundary" do
      it "rejects empty names, unknown versions and out-of-version features" do
        MCProtocol.feature_available?("").should be_false
        MCProtocol.feature_available?("basic_protocol", "").should be_false
        MCProtocol.feature_available?("sessions", "future").should be_false
        MCProtocol.feature_available?("tasks", "2026-07-28").should be_false
        MCProtocol.feature_available?("server_discover", "2025-11-25").should be_false
        MCProtocol.feature_available?("icons", "2025-06-18").should be_false
      end
    end
  end

  describe ".parse_message" do
    it "dispatches every registered method and emits no notification ids" do
      expected_methods = MCProtocol::METHODS_BY_PROTOCOL_VERSION.values.reduce { |acc, set| acc | set }
      MCProtocol::METHOD_TYPES.keys.to_set.should eq(expected_methods)

      uri = %({"uri":"file:///a"})
      task = %({"taskId":"t"})
      params = {
        "initialize"                               => %({"capabilities":{},"clientInfo":{"name":"x","version":"1"},"protocolVersion":"2025-11-25"}),
        "resources/read"                           => uri,
        "resources/subscribe"                      => uri,
        "resources/unsubscribe"                    => uri,
        "prompts/get"                              => %({"name":"p"}),
        "tools/call"                               => %({"name":"t"}),
        "logging/setLevel"                         => %({"level":"debug"}),
        "completion/complete"                      => %({"argument":{"name":"x","value":"y"},"ref":{"name":"p","type":"ref/prompt"}}),
        "sampling/createMessage"                   => %({"messages":[],"maxTokens":1}),
        "elicitation/create"                       => %({"mode":"url","message":"go","url":"https://example.org","elicitationId":"e"}),
        "subscriptions/listen"                     => %({"notifications":{}}),
        "tasks/get"                                => task,
        "tasks/result"                             => task,
        "tasks/cancel"                             => task,
        "notifications/cancelled"                  => %({"requestId":1}),
        "notifications/message"                    => %({"data":1,"level":"debug"}),
        "notifications/progress"                   => %({"progressToken":1,"progress":0,"message":"begin"}),
        "notifications/resources/updated"          => uri,
        "notifications/tasks/status"               => %({"taskId":"t","status":"working","createdAt":"a","lastUpdatedAt":"b","ttl":null}),
        "notifications/subscriptions/acknowledged" => %({"notifications":{}}),
        "notifications/elicitation/complete"       => %({"elicitationId":"e"}),
      }
      MCProtocol::METHOD_TYPES.each do |method, mapping|
        version = MCProtocol.method_available?(method, "2025-11-25") ? "2025-11-25" : "2026-07-28"
        notification = method.starts_with?("notifications/")
        id = notification ? "" : %("id":1,)
        json = %({"jsonrpc":"2.0",#{id}"method":"#{method}","params":#{params[method]? || "{}"}})
        parsed = MCProtocol.parse_message(json, protocol_version: version)
        parsed.class.should eq(mapping[0])
        JSON.parse(parsed.to_json).should eq(JSON.parse(json))
        if notification
          parsed.responds_to?(:id).should be_false
          JSON.parse(parsed.to_json).as_h.has_key?("id").should be_false
        end
      end
    end

    context "at the boundary" do
      it "dispatches roots/list without an explicit hint" do
        parsed = MCProtocol.parse_message(%({"jsonrpc":"2.0","id":1,"method":"roots/list"}))
        parsed.should be_a(MCProtocol::ListRootsRequest)
      end

      it "allows an explicit method for legacy requests" do
        MCProtocol.parse_message("{}", as: MCProtocol::ListToolsRequest).should be_a(MCProtocol::ListToolsRequest)
        MCProtocol.parse_message("{}", "tools/list", protocol_version: "2025-03-26").should be_a(MCProtocol::ListToolsRequest)
      end

      it "parses a JSON-RPC error without a method" do
        MCProtocol.parse_message(%({"jsonrpc":"2.0","error":{"code":-32700,"message":"bad"}})).should be_a(MCProtocol::JSONRPCErrorResponse)
      end
    end

    context "just past the boundary" do
      it "refuses discovery under an older version" do
        error = expect_raises(MCProtocol::UnsupportedProtocolVersionError) do
          MCProtocol.parse_message(%({"method":"server/discover"}), protocol_version: "2025-06-18")
        end
        error.message.should eq("Method server/discover is unavailable in protocol version 2025-06-18")
      end

      it "checks the revision and method even with explicit hints" do
        expect_raises(MCProtocol::ParseError, "Method mismatch: expected tools/list, got ping") do
          MCProtocol.parse_message(%({"method":"ping"}), method: "tools/list")
        end
        expect_raises(MCProtocol::ParseError, "Wrong message type for tools/list") do
          MCProtocol.parse_message(%({"method":"tools/list"}), as: MCProtocol::PingRequest)
        end
        expect_raises(MCProtocol::UnsupportedProtocolVersionError, "Method ping is unavailable in protocol version 2026-07-28") do
          MCProtocol.parse_message("{}", as: MCProtocol::PingRequest)
        end
      end

      it "refuses missing, malformed and unknown methods" do
        expect_raises(MCProtocol::ParseError, "Method cannot be nil") { MCProtocol.parse_message("{}") }
        expect_raises(MCProtocol::ParseError, "Unknown method: mystery") { MCProtocol.parse_message(%({"method":"mystery"})) }
        expect_raises(JSON::ParseException, "Unexpected") { MCProtocol.parse_message("{") }
      end
    end
  end
end

describe MCProtocol::ResultType do
  describe ".normalize" do
    it "preserves the input-required discriminator" do
      MCProtocol::ResultType.normalize("input_required").should eq("input_required")
    end

    context "at the boundary" do
      it "treats only a missing value as complete" do
        MCProtocol::ResultType.normalize(nil).should eq("complete")
      end
    end

    context "just past the boundary" do
      it "does not misclassify unknown strings as complete" do
        MCProtocol::ResultType.normalize("").should eq("")
        MCProtocol::ResultType.normalize("future").should_not eq("complete")
      end
    end
  end
end
