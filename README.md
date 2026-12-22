# MCProtocol

MCProtocol 2.0.0 provides Crystal types for the [Model Context Protocol](https://modelcontextprotocol.io/). It serializes JSON-RPC messages, selects a protocol revision, and dispatches requests and notifications. Applications supply the transport and implement the actual tools, prompts, and resources.

## Installation

Use Crystal 1.19.0 or later. Add the dependency to your project's `shard.yml` and run `shards-alpha install`. Commit the resulting lockfile with your application.

```yaml
dependencies:
  mcprotocol:
    github: crimson-knight/mcprotocol
    version: 2.0.0
```

## Choose a revision

| Revision | Negotiation | Features |
| --- | --- | --- |
| 2026-07-28 | Default | Stateless discovery, per-request metadata, input retries, cache hints, subscription streams |
| 2025-11-25 | Supported | Initialization, tasks, icons, URL elicitation, sampling with tools |
| 2025-06-18 | Supported | Initialization, form elicitation, structured tool output |
| 2025-03-26 | Legacy parsing only | Explicit method and feature checks for older messages |

```crystal
require "mcprotocol"

MCProtocol::SUPPORTED_PROTOCOL_VERSIONS
# => ["2026-07-28", "2025-11-25", "2025-06-18"]
MCProtocol.negotiate_protocol_version(nil) # => "2026-07-28"
MCProtocol.negotiate_protocol_version("2025-06-18") # => "2025-06-18"
MCProtocol.negotiate_protocol_version(["2025-06-18", "2025-11-25"]) # => "2025-11-25"
MCProtocol.method_available?("initialize") # => false
MCProtocol.feature_available?("tasks", "2025-11-25") # => true
```

For a list of peer versions, local preference order decides the result. Pass a second array to supply a custom order. An unsupported version or empty intersection raises `MCProtocol::UnsupportedProtocolVersionError`.

## Send a stateless request

A 2026-07-28 client includes its protocol version and capabilities in each request. Use `server/discover` to learn the server's supported versions or include the metadata directly on an operation.

```crystal
require "mcprotocol"

meta = MCProtocol::RequestMetaObject.new(
  MCProtocol::PROTOCOL_VERSION,
  MCProtocol::ClientCapabilities.new,
  progressToken: "search-1",
)
request = MCProtocol::CallToolRequest.new(
  MCProtocol::CallToolRequestParams.new("search", meta: meta)
)
request.id = JSON::Any.new(1_i64)
wire = request.to_json

message = MCProtocol.parse_message(wire)
if message.is_a?(MCProtocol::CallToolRequest)
  message.params.name # => "search"
end
```

`parse_message` returns a concrete request, notification, or JSON-RPC error. Pass the negotiated `protocol_version:` for stateful messages. A missing or unknown method raises `MCProtocol::ParseError`. A known method outside its revision raises `MCProtocol::UnsupportedProtocolVersionError`. Invalid JSON raises `JSON::ParseException`. Notifications have no request ID and receive no reply.

## Handle a result or retry

Decode a success response with its method-specific wrapper. For tool calls, prompt retrieval, and resource reads, the server can request input before completing an operation.

```crystal
require "mcprotocol"

wire = %({"jsonrpc":"2.0","id":1,"result":{"resultType":"input_required","requestState":"s","inputRequests":{"auth":{"method":"elicitation/create","params":{"mode":"url","message":"Sign in","url":"https://example.org/auth"}}}}})
result = MCProtocol::CallToolResultResponse.from_json(wire).result
if result.is_a?(MCProtocol::InputRequiredResult)
  result.requestState # => "s"
  result.inputRequests.try(&.keys) # => ["auth"]
end
```

Return the answers under the same keys in `inputResponses` and echo `requestState` on the retry. For older peers, `MCProtocol::ResultType.normalize(nil)` returns `"complete"`. Set `resultType` explicitly on outgoing 2026 results. Cacheable results also need `ttlMs` and `cacheScope`. Zero milliseconds means immediately stale.

## Work with a stateful peer

```crystal
require "mcprotocol"

version = MCProtocol.negotiate_protocol_version("2025-11-25")
ping = MCProtocol.parse_message(
  %({"jsonrpc":"2.0","id":2,"method":"ping"}),
  protocol_version: version,
)
ping.is_a?(MCProtocol::PingRequest) # => true
```

The [basic server](examples/basic_server.cr), [echo server](examples/echo_server.cr), and [SSE server](examples/sse_server.cr) use the stateful revision. Other examples demonstrate [elicitation](examples/elicitation_example.cr), [form schemas](examples/schema_examples.cr), and [content blocks](examples/content_blocks_example.cr).

## Development

The suite contains 793 examples. The pinned [2025-11-25 schema](mcp_protocol_versions/2025_11_25/2025_11_25_schema.json) and [2026-07-28 schema](mcp_protocol_versions/2026_07_28/2026_07_28_schema.json) are available offline.

```sh
shasum -a 256 -c mcp_protocol_versions/SHA256SUMS
shards-alpha install --frozen --skip-postinstall --skip-executables
crystal-alpha tool format --check src spec examples scripts
amber-lsp check --all --format text
amber-lsp check --since origin/main --format text
crystal-alpha build --no-codegen --warnings all --error-on-warnings src/mcprotocol.cr
for file in examples/*.cr; do
  crystal-alpha build --no-codegen --warnings all --error-on-warnings "$file"
done
crystal-alpha spec --warnings all --error-on-warnings
```

See [Breaking changes](BREAKING_CHANGES.md) for the 1.0.0 migration. Contributions are welcome at [crimson-knight/mcprotocol](https://github.com/crimson-knight/mcprotocol).

## License

[MIT](LICENSE). Originally created by [Margret Riegert](https://github.com/nobodywasishere).
