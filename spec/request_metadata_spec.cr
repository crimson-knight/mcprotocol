require "./spec_helper"

private def check_metadata(type : T.class, fields : String) forall T
  describe type do
    describe ".from_json" do
      it "retains a string progress token" do
        json = "{" + [fields, %("_meta":{"progressToken":"work"})].reject(&.empty?).join(",") + "}"
        JSON.parse(type.from_json(json).to_json).should eq(JSON.parse(json))
      end

      context "at the boundary" do
        {"", %("_meta":{"progressToken":0}), %("_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{},"progressToken":"p","traceparent":"abc","baggage":"k=v"})}.each do |metadata|
          it "preserves #{metadata.empty? ? "omitted metadata" : metadata}" do
            json = "{" + [fields, metadata].reject(&.empty?).join(",") + "}"
            JSON.parse(type.from_json(json).to_json).should eq(JSON.parse(json))
          end
        end
      end

      context "just past the boundary" do
        it "refuses a partial 2026 envelope" do
          json = "{" + [fields, %("_meta":{"io.modelcontextprotocol/protocolVersion":"2026-07-28"})].reject(&.empty?).join(",") + "}"
          error = expect_raises(JSON::SerializableError, /Couldn't parse .*RequestMetaObject/) { type.from_json(json) }
          error.attribute.should eq("_meta")
        end
      end
    end
  end
end

check_metadata(MCProtocol::CallToolRequestParams, %("name":"run"))
check_metadata(MCProtocol::CompleteRequestParams, %("argument":{"name":"x","value":"y"},"ref":{"type":"ref/prompt","name":"p"}))
check_metadata(MCProtocol::GetPromptRequestParams, %("name":"p"))
check_metadata(MCProtocol::PaginatedRequestParams, %("cursor":"p"))
check_metadata(MCProtocol::ListToolsRequestParams, "")
check_metadata(MCProtocol::ListPromptsRequestParams, "")
check_metadata(MCProtocol::ListResourcesRequestParams, "")
check_metadata(MCProtocol::ListResourceTemplatesRequestParams, "")
check_metadata(MCProtocol::ReadResourceRequestParams, %("uri":"file:///a"))
check_metadata(MCProtocol::RequestParams, "")
check_metadata(MCProtocol::ResourceRequestParams, %("uri":"file:///a"))
check_metadata(MCProtocol::InputResponseRequestParams, %("requestState":"s"))
check_metadata(MCProtocol::SubscriptionsListenRequestParams, %("notifications":{}))
