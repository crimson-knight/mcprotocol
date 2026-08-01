module MCProtocol
  # Error response telling the client it must complete a URL elicitation before
  # the request can proceed.
  #
  # Introduced in MCP protocol version 2025-11-25 (JSON-RPC error code -32003).
  # Superseded in 2026-07-28 by the Multi Round-Trip Requests pattern, where the
  # server returns an `InputRequiredResult` instead of an error.
  class URLElicitationRequiredError
    include JSON::Serializable

    getter error : Error
    getter id : RequestId?
    getter jsonrpc : String = "2.0"

    def initialize(@error : Error, @id : RequestId? = nil, @jsonrpc : String = "2.0")
    end
  end
end
