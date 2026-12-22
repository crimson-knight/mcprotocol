require "./spec_helper"
require "digest/sha256"

describe "Pinned MCP schemas" do
  describe ".hexdigest" do
    {"2025_11_25", "2026_07_28"}.each do |version|
      it "matches the SHA256SUMS entry for #{version}" do
        path = "mcp_protocol_versions/#{version}/#{version}_schema.json"
        digest = Digest::SHA256.hexdigest(File.read(File.expand_path("../#{path}", __DIR__)))
        manifest = File.read_lines(File.expand_path("../mcp_protocol_versions/SHA256SUMS", __DIR__))
        manifest.should contain("#{digest}  #{path}")
      end
    end
  end
end
