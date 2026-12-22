require "./spec_helper"

describe MCProtocol::URIConverter do
  describe ".from_json" do
    it "reads a URI with a query and fragment" do
      parser = JSON::PullParser.new(%("https://example.org/a?q=b#c"))
      MCProtocol::URIConverter.from_json(parser).to_s.should eq("https://example.org/a?q=b#c")
    end

    context "at the boundary" do
      it "accepts an empty relative reference" do
        MCProtocol::URIConverter.from_json(JSON::PullParser.new(%(""))).to_s.should eq("")
      end
    end

    context "just past the boundary" do
      it "rejects null instead of a URI string" do
        expect_raises(JSON::ParseException, "Expected String") do
          MCProtocol::URIConverter.from_json(JSON::PullParser.new("null"))
        end
      end
    end
  end

  describe ".to_json" do
    it "writes an escaped file URI" do
      json = JSON.build { |builder| MCProtocol::URIConverter.to_json(URI.parse("file:///a%20b"), builder) }
      json.should eq(%("file:///a%20b"))
    end

    context "at the boundary" do
      it "writes an empty reference as an empty string" do
        JSON.build { |builder| MCProtocol::URIConverter.to_json(URI.parse(""), builder) }.should eq(%(""))
      end
    end

    context "just past the boundary" do
      it "refuses a write before the document starts" do
        builder = JSON::Builder.new(IO::Memory.new)
        expect_raises(JSON::Error, "Write before start_document") do
          MCProtocol::URIConverter.to_json(URI.parse(""), builder)
        end
      end
    end
  end
end
