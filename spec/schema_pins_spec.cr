require "./spec_helper"
require "digest/sha256"

describe "Pinned MCP schemas" do
  describe ".hexdigest" do
    it "pins exactly two paths" do
      File.read_lines(File.expand_path("../mcp_protocol_versions/SHA256SUMS", __DIR__)).size.should eq(2)
    end

    context "at the boundary" do
      it "uses 64 hexadecimal characters per digest" do
        File.read_lines(File.expand_path("../mcp_protocol_versions/SHA256SUMS", __DIR__)).each do |line|
          line.should match(/^[0-9a-f]{64}  mcp_protocol_versions\//)
        end
      end
    end

    context "just past the boundary" do
      it "detects one appended byte" do
        bytes = File.read(File.expand_path("../mcp_protocol_versions/2026_07_28/2026_07_28_schema.json", __DIR__))
        Digest::SHA256.hexdigest(bytes + " ").should_not eq(Digest::SHA256.hexdigest(bytes))
      end
    end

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
