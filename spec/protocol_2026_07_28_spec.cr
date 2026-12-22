require "./spec_helper"

# Covers the MCP 2025-11-25 and 2026-07-28 additions. Example payloads follow the
# shapes in the machine-readable schemas at
# https://github.com/modelcontextprotocol/modelcontextprotocol/tree/main/schema
describe "MCP 2025-11-25 and 2026-07-28 support" do
  describe "version constants" do
    it "names every revision explicitly" do
      MCProtocol::PROTOCOL_VERSION_2026_07_28.should eq("2026-07-28")
      MCProtocol::PROTOCOL_VERSION_2025_11_25.should eq("2025-11-25")
      MCProtocol::PROTOCOL_VERSION_2025_06_18.should eq("2025-06-18")
      MCProtocol::PROTOCOL_VERSION_2025_03_26.should eq("2025-03-26")
    end

    it "advertises the three negotiable versions newest-first" do
      MCProtocol::SUPPORTED_PROTOCOL_VERSIONS.should eq(["2026-07-28", "2025-11-25", "2025-06-18"])
      MCProtocol::PROTOCOL_VERSION.should eq("2026-07-28")
      MCProtocol::PREVIOUS_PROTOCOL_VERSION.should eq("2025-11-25")
      MCProtocol::LEGACY_PROTOCOL_VERSION.should eq("2025-03-26")
    end
  end

  describe "version negotiation matrix" do
    it "accepts each supported version when asked for singly" do
      MCProtocol.negotiate_protocol_version("2026-07-28").should eq("2026-07-28")
      MCProtocol.negotiate_protocol_version("2025-11-25").should eq("2025-11-25")
      MCProtocol.negotiate_protocol_version("2025-06-18").should eq("2025-06-18")
    end

    it "rejects an unknown version" do
      expect_raises(MCProtocol::UnsupportedProtocolVersionError, /Unsupported protocol version: 1999-01-01/) do
        MCProtocol.negotiate_protocol_version("1999-01-01")
      end
    end

    it "picks the highest mutually supported version from a peer's list" do
      MCProtocol.negotiate_protocol_version(["2025-06-18", "2026-07-28", "2025-11-25"]).should eq("2026-07-28")
      MCProtocol.negotiate_protocol_version(["2025-06-18", "2025-11-25"]).should eq("2025-11-25")
      MCProtocol.negotiate_protocol_version(["2025-06-18"]).should eq("2025-06-18")
    end

    it "ignores versions the peer offers that we do not support" do
      MCProtocol.negotiate_protocol_version(["2099-01-01", "2025-11-25"]).should eq("2025-11-25")
    end

    it "raises when there is no overlap at all" do
      expect_raises(MCProtocol::UnsupportedProtocolVersionError, /No mutually supported protocol version/) do
        MCProtocol.negotiate_protocol_version(["2025-03-26", "2024-11-05"])
      end
    end

    it "honors a caller-supplied server support list" do
      MCProtocol.negotiate_protocol_version(["2026-07-28", "2025-06-18"], ["2025-06-18"]).should eq("2025-06-18")
    end
  end

  describe "per-version method tables" do
    it "knows what 2026-07-28 added" do
      MCProtocol.method_available?("server/discover", "2026-07-28").should be_true
      MCProtocol.method_available?("subscriptions/listen", "2026-07-28").should be_true
      MCProtocol.method_available?("server/discover", "2025-11-25").should be_false
    end

    it "knows what 2026-07-28 removed" do
      %w(initialize ping logging/setLevel resources/subscribe resources/unsubscribe
        notifications/initialized notifications/roots/list_changed).each do |removed|
        MCProtocol.method_available?(removed, "2025-06-18").should be_true
        MCProtocol.method_available?(removed, "2026-07-28").should be_false
      end
    end

    it "knows tasks were core only in 2025-11-25" do
      MCProtocol.method_available?("tasks/get", "2025-11-25").should be_true
      MCProtocol.method_available?("tasks/get", "2025-06-18").should be_false
      # Moved into the io.modelcontextprotocol/tasks extension in 2026-07-28.
      MCProtocol.method_available?("tasks/get", "2026-07-28").should be_false
      MCProtocol.feature_available?("tasks", "2025-11-25").should be_true
      MCProtocol.feature_available?("tasks", "2026-07-28").should be_false
    end

    it "tracks features added by 2026-07-28" do
      %w(stateless server_discover mrtr cache_hints subscriptions_listen).each do |feature|
        MCProtocol.feature_available?(feature, "2026-07-28").should be_true
        MCProtocol.feature_available?(feature, "2025-06-18").should be_false
      end
    end

    it "keeps 2025-06-18 features available in later versions" do
      MCProtocol.feature_available?("elicitation", "2025-06-18").should be_true
      MCProtocol.feature_available?("elicitation", "2026-07-28").should be_true
    end
  end

  describe "server/discover (2026-07-28)" do
    it "round-trips a request" do
      json = %({"jsonrpc":"2.0","id":1,"method":"server/discover","params":{"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}}}})
      req = MCProtocol::DiscoverRequest.from_json(json)
      req.method.should eq("server/discover")
      req.id.should_not be_nil
      meta = req.params.meta
      meta.should be_a(MCProtocol::RequestMetaObject)
      meta.protocol_version.should eq("2026-07-28") if meta.is_a?(MCProtocol::RequestMetaObject)
      MCProtocol::DiscoverRequest.from_json(req.to_json).method.should eq("server/discover")
    end

    it "round-trips a result advertising every supported version" do
      json = %({"resultType":"complete","supportedVersions":["2026-07-28","2025-11-25"],"capabilities":{"tools":{"listChanged":true}},"instructions":"Use the search tool first.","ttlMs":60000,"cacheScope":"public"})
      result = MCProtocol::DiscoverResult.from_json(json)
      result.supportedVersions.should eq(["2026-07-28", "2025-11-25"])
      result.capabilities.tools.not_nil!.listChanged.should be_true
      result.ttlMs.should eq(60000)
      result.cacheScope.should eq("public")
      result.resultType.should eq(MCProtocol::ResultType::COMPLETE)

      again = MCProtocol::DiscoverResult.from_json(result.to_json)
      again.supportedVersions.should eq(result.supportedVersions)
      again.instructions.should eq("Use the search tool first.")
    end

    it "feeds discover output straight into negotiation" do
      result = MCProtocol::DiscoverResult.from_json(
        %({"resultType":"complete","supportedVersions":["2025-11-25","2025-06-18"],"capabilities":{},"ttlMs":0,"cacheScope":"public"}))
      MCProtocol.negotiate_protocol_version(result.supportedVersions).should eq("2025-11-25")
    end

    it "is constructible" do
      result = MCProtocol::DiscoverResult.new(
        supportedVersions: MCProtocol::SUPPORTED_PROTOCOL_VERSIONS,
        capabilities: MCProtocol::ServerCapabilities.new,
        instructions: "hello",
        ttlMs: 1000_u64,
      )
      JSON.parse(result.to_json)["supportedVersions"].as_a.size.should eq(3)
    end
  end

  describe "request _meta envelope (2026-07-28)" do
    it "parses the namespaced keys" do
      meta = MCProtocol::RequestMetaObject.from_json(
        %({"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{"elicitation":{}},"io.modelcontextprotocol/clientInfo":{"name":"claude-desktop","version":"1.0.0"},"io.modelcontextprotocol/logLevel":"debug","progressToken":"abc"}))
      meta.protocol_version.should eq("2026-07-28")
      meta.client_info.not_nil!.name.should eq("claude-desktop")
      meta.log_level.should eq(MCProtocol::LoggingLevel::Debug)
      meta.progressToken.should_not be_nil
    end

    it "preserves unknown _meta keys such as OpenTelemetry trace context" do
      json = %({"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{},"traceparent":"00-abc-def-01","baggage":"k=v"})
      meta = MCProtocol::RequestMetaObject.from_json(json)
      meta.json_unmapped["traceparent"].as_s.should eq("00-abc-def-01")
      round = JSON.parse(meta.to_json)
      round["traceparent"].as_s.should eq("00-abc-def-01")
      round["baggage"].as_s.should eq("k=v")
    end

    it "round-trips a result _meta carrying serverInfo" do
      meta = MCProtocol::ResultMetaObject.from_json(%({"io.modelcontextprotocol/serverInfo":{"name":"amber","version":"2.0.0"}}))
      meta.server_info.not_nil!.name.should eq("amber")
      JSON.parse(meta.to_json)["io.modelcontextprotocol/serverInfo"]["name"].as_s.should eq("amber")
    end
  end

  describe "Multi Round-Trip Requests (2026-07-28)" do
    it "parses an input_required result carrying an elicitation" do
      json = %({"resultType":"input_required","requestState":"opaque-state-1","inputRequests":{"confirm":{"method":"elicitation/create","params":{"message":"Approve?","requestedSchema":{"type":"object","properties":{}}}}}})
      result = MCProtocol::InputRequiredResult.from_json(json)
      result.resultType.should eq(MCProtocol::ResultType::INPUT_REQUIRED)
      result.requestState.should eq("opaque-state-1")
      requested = result.inputRequests.not_nil!["confirm"]
      requested.should be_a(MCProtocol::ElicitRequest)
      requested.as(MCProtocol::ElicitRequest).params.message.should eq("Approve?")
    end

    it "discriminates each arm of the InputRequest union" do
      sampling = MCProtocol::InputRequest.from_json(
        %({"method":"sampling/createMessage","params":{"maxTokens":100,"messages":[]}}))
      sampling.should be_a(MCProtocol::CreateMessageRequest)

      roots = MCProtocol::InputRequest.from_json(%({"method":"roots/list"}))
      roots.should be_a(MCProtocol::ListRootsRequest)

      elicit = MCProtocol::InputRequest.from_json(
        %({"method":"elicitation/create","params":{"message":"hi","requestedSchema":{"type":"object","properties":{}}}}))
      elicit.should be_a(MCProtocol::ElicitRequest)
    end

    it "parses the client's inputResponses on the retry" do
      params = MCProtocol::CallToolRequestParams.from_json(
        %({"name":"deploy","requestState":"opaque-state-1","inputResponses":{"confirm":{"action":"accept","content":{"ok":true}}}}))
      params.name.should eq("deploy")
      params.requestState.should eq("opaque-state-1")
      answer = params.inputResponses.not_nil!["confirm"]
      answer.should be_a(MCProtocol::ElicitResult)
      answer.as(MCProtocol::ElicitResult).action.should eq("accept")
    end

    it "round-trips the tools/call envelope in both arms" do
      pending_json = %({"jsonrpc":"2.0","id":7,"result":{"resultType":"input_required","requestState":"s"}})
      pending = MCProtocol::CallToolResultResponse.from_json(pending_json)
      pending.result.should be_a(MCProtocol::InputRequiredResult)

      done_json = %({"jsonrpc":"2.0","id":7,"result":{"resultType":"complete","content":[{"type":"text","text":"done"}]}})
      done = MCProtocol::CallToolResultResponse.from_json(done_json)
      done.result.should be_a(MCProtocol::CallToolResult)
      done.result.as(MCProtocol::CallToolResult).content.size.should eq(1)
    end
  end

  describe "cache hints (2026-07-28)" do
    it "parses ttlMs and cacheScope on every list result" do
      tools = MCProtocol::ListToolsResult.from_json(
        %({"resultType":"complete","ttlMs":300000,"cacheScope":"private","tools":[]}))
      tools.ttlMs.should eq(300000)
      tools.cacheScope.should eq("private")
      tools.resultType.should eq("complete")

      prompts = MCProtocol::ListPromptsResult.from_json(%({"resultType":"complete","ttlMs":0,"cacheScope":"public","prompts":[]}))
      prompts.ttlMs.should eq(0)

      resources = MCProtocol::ListResourcesResult.from_json(%({"resultType":"complete","ttlMs":1,"cacheScope":"public","resources":[]}))
      resources.cacheScope.should eq("public")

      templates = MCProtocol::ListResourceTemplatesResult.from_json(%({"resultType":"complete","ttlMs":2,"cacheScope":"public","resourceTemplates":[]}))
      templates.ttlMs.should eq(2)

      read = MCProtocol::ReadResourceResult.from_json(%({"resultType":"complete","ttlMs":3,"cacheScope":"private","contents":[]}))
      read.cacheScope.should eq("private")
    end

    it "emits the hints when set" do
      result = MCProtocol::ListToolsResult.new(tools: [] of MCProtocol::Tool)
      result.ttlMs = 5000_u64
      result.cacheScope = "public"
      result.resultType = MCProtocol::ResultType::COMPLETE
      parsed = JSON.parse(result.to_json)
      parsed["ttlMs"].as_i.should eq(5000)
      parsed["cacheScope"].as_s.should eq("public")
    end

    it "round-trips the standalone CacheableResult shape" do
      cacheable = MCProtocol::CacheableResult.from_json(%({"resultType":"complete","ttlMs":42,"cacheScope":"private"}))
      cacheable.ttlMs.should eq(42)
      MCProtocol::CacheableResult.from_json(cacheable.to_json).cacheScope.should eq("private")
    end
  end

  describe "resultType backward compatibility" do
    it "treats an absent resultType as complete, per the 2026-07-28 rule" do
      legacy = MCProtocol::CallToolResult.from_json(%({"content":[{"type":"text","text":"hi"}]}))
      legacy.resultType.should be_nil
      MCProtocol::ResultType.normalize(legacy.resultType).should eq("complete")
      MCProtocol::ResultType.normalize("input_required").should eq("input_required")
    end

    it "does not emit resultType for results that never set it" do
      legacy = MCProtocol::CallToolResult.new(content: [] of MCProtocol::ContentBlock)
      JSON.parse(legacy.to_json).as_h.has_key?("resultType").should be_false
    end
  end

  describe "subscriptions/listen (2026-07-28)" do
    it "round-trips the request" do
      json = %({"jsonrpc":"2.0","id":3,"method":"subscriptions/listen","params":{"notifications":{"toolsListChanged":true,"resourceSubscriptions":["file:///a"]}}})
      req = MCProtocol::SubscriptionsListenRequest.from_json(json)
      req.params.notifications.toolsListChanged.should be_true
      req.params.notifications.resourceSubscriptions.should eq(["file:///a"])
      MCProtocol::SubscriptionsListenRequest.from_json(req.to_json).method.should eq("subscriptions/listen")
    end

    it "round-trips the result carrying the minted subscription id" do
      result = MCProtocol::SubscriptionsListenResult.from_json(
        %({"resultType":"complete","_meta":{"io.modelcontextprotocol/subscriptionId":"sub-1"}}))
      result.meta.subscription_id.should_not be_nil
      JSON.parse(result.to_json)["_meta"]["io.modelcontextprotocol/subscriptionId"].as_s.should eq("sub-1")
    end

    it "round-trips the acknowledgment notification" do
      notif = MCProtocol::SubscriptionsAcknowledgedNotification.from_json(
        %({"jsonrpc":"2.0","method":"notifications/subscriptions/acknowledged","params":{"notifications":{"toolsListChanged":true}}}))
      notif.method.should eq("notifications/subscriptions/acknowledged")
      notif.params.notifications.toolsListChanged.should be_true
    end
  end

  describe "error types (2026-07-28 code allocation)" do
    it "uses the renumbered codes from the -32020..-32099 MCP range" do
      MCProtocol::Errors::HeaderMismatchError::CODE.should eq(-32020)
      MCProtocol::Errors::MissingRequiredClientCapabilityError::CODE.should eq(-32021)
      MCProtocol::Errors::UnsupportedProtocolVersionError::CODE.should eq(-32022)
    end

    it "keeps the standard JSON-RPC codes" do
      MCProtocol::Errors::ParseError::CODE.should eq(-32700)
      MCProtocol::Errors::InvalidRequestError::CODE.should eq(-32600)
      MCProtocol::Errors::MethodNotFoundError::CODE.should eq(-32601)
      MCProtocol::Errors::InvalidParamsError::CODE.should eq(-32602)
      MCProtocol::Errors::InternalError::CODE.should eq(-32603)
    end

    it "builds and round-trips an error response" do
      data = MCProtocol::Errors::UnsupportedProtocolVersionData.new("bad", MCProtocol::SUPPORTED_PROTOCOL_VERSIONS)
      resp = MCProtocol::Errors::UnsupportedProtocolVersionError.build("bad version", data, JSON::Any.new(1_i64))
      parsed = MCProtocol::Errors::UnsupportedProtocolVersionError.from_json(resp.to_json)
      parsed.error.code.should eq(-32022)
      parsed.error.message.should eq("bad version")
    end

    it "does not collide with the raisable exceptions of the same name" do
      MCProtocol::UnsupportedProtocolVersionError.new("x").should be_a(Exception)
      MCProtocol::ParseError.new("x").should be_a(Exception)
    end

    it "round-trips the split JSON-RPC responses added in 2025-11-25" do
      err = MCProtocol::JSONRPCErrorResponse.from_json(%({"jsonrpc":"2.0","id":null,"error":{"code":-32700,"message":"bad json"}}))
      err.error.code.should eq(-32700)
      ok = MCProtocol::JSONRPCResultResponse.from_json(%({"jsonrpc":"2.0","id":1,"result":{}}))
      ok.jsonrpc.should eq("2.0")
    end
  end

  describe "2025-11-25 additions" do
    it "round-trips icons on tools, prompts and implementations" do
      tool = MCProtocol::Tool.from_json(
        %({"name":"search","inputSchema":{"type":"object"},"icons":[{"src":"https://e.dev/i.png","mimeType":"image/png","sizes":["48x48"],"theme":"dark"}]}))
      icon = tool.icons.not_nil!.first
      icon.src.should eq("https://e.dev/i.png")
      icon.theme.should eq("dark")
      JSON.parse(tool.to_json)["icons"][0]["sizes"][0].as_s.should eq("48x48")

      impl = MCProtocol::Implementation.from_json(
        %({"name":"amber","version":"2.0.0","description":"Amber MCP","websiteUrl":"https://amberframework.org","icons":[{"src":"data:image/png;base64,AA"}]}))
      impl.description.should eq("Amber MCP")
      impl.websiteUrl.should eq("https://amberframework.org")
      impl.icons.not_nil!.size.should eq(1)

      prompt = MCProtocol::Prompt.from_json(%({"name":"p","icons":[{"src":"x"}]}))
      prompt.icons.not_nil!.first.src.should eq("x")
    end

    it "round-trips tool execution metadata" do
      tool = MCProtocol::Tool.from_json(%({"name":"deploy","inputSchema":{"type":"object"},"execution":{"taskSupport":"required"}}))
      tool.execution.not_nil!.taskSupport.should eq("required")
    end

    it "round-trips tool_use and tool_result sampling content" do
      use = MCProtocol::ToolUseContent.from_json(%({"type":"tool_use","id":"tu-1","name":"search","input":{"q":"crystal"}}))
      use.id.should eq("tu-1")
      use.input["q"].as_s.should eq("crystal")

      res = MCProtocol::ToolResultContent.from_json(
        %({"type":"tool_result","toolUseId":"tu-1","content":[{"type":"text","text":"found"}],"isError":false}))
      res.toolUseId.should eq("tu-1")
      res.content.size.should eq(1)
      MCProtocol::ToolResultContent.from_json(res.to_json).toolUseId.should eq("tu-1")
    end

    it "discriminates every arm of the sampling content union" do
      MCProtocol::SamplingMessageContentBlock.from_json(%({"type":"text","text":"hi"})).should be_a(MCProtocol::TextContent)
      MCProtocol::SamplingMessageContentBlock.from_json(%({"type":"image","data":"AA","mimeType":"image/png"})).should be_a(MCProtocol::ImageContent)
      MCProtocol::SamplingMessageContentBlock.from_json(%({"type":"audio","data":"AA","mimeType":"audio/wav"})).should be_a(MCProtocol::AudioContent)
      MCProtocol::SamplingMessageContentBlock.from_json(%({"type":"tool_use","id":"1","name":"n","input":{}})).should be_a(MCProtocol::ToolUseContent)
      MCProtocol::SamplingMessageContentBlock.from_json(%({"type":"tool_result","toolUseId":"1","content":[]})).should be_a(MCProtocol::ToolResultContent)
    end

    it "does not decode audio as an image in the ContentBlock union" do
      # ImageContent and AudioContent are structurally identical apart from
      # `type`, so this is the regression guard for the discriminator.
      block = MCProtocol::ContentBlock.from_json(%({"type":"audio","data":"AA","mimeType":"audio/wav"}))
      block.should be_a(MCProtocol::AudioContent)
      MCProtocol::ContentBlock.from_json(%({"type":"image","data":"AA","mimeType":"image/png"})).should be_a(MCProtocol::ImageContent)
    end

    it "round-trips a sampling message carrying a tool call" do
      msg = MCProtocol::SamplingMessage.from_json(
        %({"role":"assistant","content":{"type":"tool_use","id":"tu-9","name":"search","input":{}},"_meta":{"k":"v"}}))
      msg.content.should be_a(MCProtocol::ToolUseContent)
      msg.meta.not_nil!["k"].as_s.should eq("v")
    end

    it "round-trips both elicitation modes" do
      url = MCProtocol::ElicitRequestURLParams.from_json(
        %({"mode":"url","message":"Sign in","url":"https://example.com/auth","elicitationId":"e-1"}))
      url.url.should eq("https://example.com/auth")
      url.elicitationId.should eq("e-1")

      form = MCProtocol::ElicitRequestFormParams.from_json(
        %({"mode":"form","message":"Name?","requestedSchema":{"type":"object","properties":{}}}))
      form.mode.should eq("form")
      form.message.should eq("Name?")

      # The mode guard keeps the two apart.
      expect_raises(JSON::SerializableError, /expected mode "url", got "form"/) do
        MCProtocol::ElicitRequestURLParams.from_json(%({"mode":"form","message":"x","url":"y"}))
      end
    end

    it "round-trips the tasks subsystem" do
      task = MCProtocol::Task.from_json(
        %({"taskId":"t-1","status":"working","createdAt":"2026-01-01T00:00:00Z","lastUpdatedAt":"2026-01-01T00:00:01Z","ttl":null,"pollInterval":500}))
      task.status.should eq(MCProtocol::TaskStatus::Working)
      task.ttl.should be_nil
      task.pollInterval.should eq(500)
      # `ttl` is explicitly nullable and must stay on the wire.
      JSON.parse(task.to_json).as_h.has_key?("ttl").should be_true

      MCProtocol::TaskStatus.parse("input_required").should eq(MCProtocol::TaskStatus::InputRequired)

      created = MCProtocol::CreateTaskResult.from_json(
        %({"task":{"taskId":"t-2","status":"completed","createdAt":"a","lastUpdatedAt":"b","ttl":10}}))
      created.task.taskId.should eq("t-2")

      listed = MCProtocol::ListTasksResult.from_json(%({"tasks":[],"nextCursor":"c"}))
      listed.nextCursor.should eq("c")

      req = MCProtocol::GetTaskRequest.from_json(%({"jsonrpc":"2.0","id":1,"method":"tasks/get","params":{"taskId":"t-1"}}))
      req.params.taskId.should eq("t-1")

      notif = MCProtocol::TaskStatusNotification.from_json(
        %({"jsonrpc":"2.0","method":"notifications/tasks/status","params":{"taskId":"t-1","status":"failed","createdAt":"a","lastUpdatedAt":"b","ttl":null}}))
      notif.params.status.should eq(MCProtocol::TaskStatus::Failed)
    end

    it "round-trips capability extensions" do
      caps = MCProtocol::ServerCapabilities.from_json(
        %({"tools":{"listChanged":true},"extensions":{"io.modelcontextprotocol/tasks":{"enabled":true}}}))
      caps.extensions.not_nil!["io.modelcontextprotocol/tasks"]["enabled"].as_bool.should be_true
      JSON.parse(caps.to_json)["extensions"]["io.modelcontextprotocol/tasks"]["enabled"].as_bool.should be_true
    end

    it "carries JSON-RPC envelope fields on message types" do
      req = MCProtocol::CallToolRequest.from_json(
        %({"jsonrpc":"2.0","id":42,"method":"tools/call","params":{"name":"t"}}))
      req.jsonrpc.should eq("2.0")
      req.id.not_nil!.as_i.should eq(42)
    end
  end

  describe "source compatibility with 2025-06-18" do
    it "still parses a 2025-06-18 payload with no new fields" do
      req = MCProtocol::CallToolRequest.from_json(%({"method":"tools/call","params":{"name":"echo","arguments":{"a":1}}}))
      req.params.name.should eq("echo")
      req.params.inputResponses.should be_nil
      req.params.requestState.should be_nil
      req.id.should be_nil
    end

    it "keeps the original constructors working unchanged" do
      params = MCProtocol::CallToolRequestParams.new("echo")
      MCProtocol::CallToolRequest.new(params).method.should eq("tools/call")

      tool = MCProtocol::Tool.new(MCProtocol::ToolInputSchema.new, "search")
      tool.icons.should be_nil
      tool.execution.should be_nil
    end

    it "parses new methods through parse_message" do
      parsed = MCProtocol.parse_message(
        %({"jsonrpc":"2.0","id":1,"method":"server/discover","params":{"_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}}}}))
      parsed.should be_a(MCProtocol::DiscoverRequest)
    end
  end
end
