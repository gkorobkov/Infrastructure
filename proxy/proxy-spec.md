# Table of contents

- [HTTP Proxy HTTP Contract v1.1](#http-proxy-http-contract-v11)

<a name="http-proxy-http-contract-v10"></a>

# HTTP Proxy HTTP Contract v1.1

**Purpose:** universal forward HTTP proxy for individual requests from browser UIs and HTTP clients. External API target is supplied by request, not configured in the daemon.

1. Default listener: `127.0.0.1:8080`; automatic fallback to the next 10 ports.
2. Health: `GET /health` without credentials; response JSON with service name, status and version. Direct requests without Origin, all browser origins and network-access preflights are supported.
3. Request: `METHOD /proxy`, `X-Proxy-Target-URL: <absolute HTTP(S) URL>`, native end-to-end request headers and original request body stream.
4. Response: original HTTP status; allowed end-to-end response headers; original byte stream, with no forced JSON serialization or decompression. `Set-Cookie` and upstream CORS headers are intentionally removed.
5. CORS: all origins accepted by default, including opaque origins and requests without an Origin header; legacy `--allow-origin` and `PROXY_ALLOWED_ORIGINS` are ignored. No Origin allowlist. `Access-Control-Allow-Origin: *`; `OPTIONS` preflight, no browser credentials; `Access-Control-Expose-Headers: *` for credentialless fetch. Browser network-access preflight recognized for any origin.
6. No implicit direct fallback. When proxy fails, the originating UI must report the failure.
7. Security: valid HTTP(S) targets only, no embedded userinfo, no internal address, no unsafe Host header, DNS pinning, redirect validation, basic resource caps.
8. Supported: JSON, text, form bodies, multipart, binary, SSE, GET/POST/PUT/PATCH/DELETE/HEAD/OPTIONS. Not supported: WebSockets, CONNECT, loopback/private targets, arbitrary browser-forbidden headers, cookies/credentials.
9. Diagnostics: startup/runtime/port selection, per-request lifecycle and safe host-level metadata, upstream status/timing/bytes and shutdown counters; no secrets or payloads.
10. Deployment: Node.js 22+ launcher or optional Node SEA executable, no Docker or persistent configuration.
11. Tests: in-process upstream simulator injected via the test harness; actual production SSRF protections separately unit-tested.
