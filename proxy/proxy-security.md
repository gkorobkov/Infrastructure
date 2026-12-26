# Table of contents

- [HTTP Proxy Security Model](#http-proxy-security-model)

# HTTP Proxy Security Model

The proxy lets any browser origin or direct HTTP client call public external APIs without depending on the external server's CORS response. There is no Origin allowlist or authentication. Browser local-network permissions may limit access, but any page granted access to localhost can use the relay. Do not expose the loopback listener or keep the proxy running unnecessarily.

Threats addressed:

- **Private-network access / SSRF:** public IP checks on every DNS address, for IPv4 and IPv6, plus pinned DNS at socket connection time.
- **DNS rebinding:** the connection uses validated resolved addresses rather than resolving a second time.
- **Redirect SSRF:** each Location target is rechecked, credentials removed on cross-origin redirects, streaming bodies never silently replayed.
- **Browser access:** unrestricted origins by design. A custom target header prevents ordinary HTML forms from selecting a target, but scripts allowed by browser local-network access can use the proxy; this is not authentication.
- **Host spoofing:** Host must match the loopback listener and actual port.
- **Sensitive data:** only canonical origin and target hostname/protocol/port metadata, no full target URLs, raw headers, credentials, query strings or bodies; upstream response cookies are stripped.
- **Resource abuse:** header, request body, redirect and time constraints; network listener on loopback only.

Limitations: any local process or website with local-network access can use the proxy to send requests to public APIs using the computer’s network connection. Browser extensions and XSS can do the same. Browser request headers unavailable through Fetch cannot be transmitted. This proxy does not provide authentication, anonymity, encryption of HTTP traffic, or a confidential server-side key vault. HTTPS localhost is a future optional feature.
