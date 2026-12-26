# Table of contents

- [1. Download Infrastructure](#1-download-infrastructure)
  - [1.1. Option A — Git](#11-option-a--git)
  - [1.2. Option B — ZIP](#12-option-b--zip)
- [2. Install and start Proxy](#2-install-and-start-proxy)
  - [2.1. Option A — Finder/Explorer preparation and browser verification (no graphical installer)](#21-option-a--finderexplorer-preparation-and-browser-verification-no-graphical-installer)
  - [2.2. Option B — Proxy installation and start files](#22-option-b--proxy-installation-and-start-files)
  - [2.3. Option C — Manual installation and commands to start Proxy](#23-option-c--manual-installation-and-commands-to-start-proxy)
- [3. How it works](#3-how-it-works)
- [4. API contract](#4-api-contract)
- [5. Security boundaries](#5-security-boundaries)
- [6. Troubleshooting — problems and limitations](#6-troubleshooting--problems-and-limitations)
  - [6.1. Diagnostic logs](#61-diagnostic-logs)

<a name="universal-http-proxy"></a>

**Universal HTTP Proxy**

[Russian setup guide](README_proxy_Setup_ru.md)

Small provider- and client-neutral HTTP relay for browser requests to public external HTTP(S) APIs without direct CORS support. No Docker, YAML, API registration, user account or HTTPS certificate required.

# 1. Download Infrastructure

If Infrastructure is already downloaded, reuse the existing copy and update it if needed using the method originally used. Choose **only one** method: [A — Git](#11-option-a--git) or [B — ZIP](#12-option-b--zip).

## 1.1. Option A — Git

**If the repository has already been cloned:** open Terminal (macOS/Linux) or PowerShell (Windows) in the root of your existing `Infrastructure` repository and run:

```bash
git pull --ff-only
```

If Git reports a conflict or local changes, preserve your changes and resolve the issue before continuing.

**If you do not have the repository yet:** run the following from the desired parent directory:

```bash
git clone https://github.com/gkorobkov/Infrastructure.git
cd Infrastructure
```

## 1.2. Option B — ZIP

Open [Infrastructure](https://github.com/gkorobkov/Infrastructure), select Code → Download ZIP or [download the archive](https://github.com/gkorobkov/Infrastructure/archive/refs/heads/main.zip), extract it, and open Infrastructure-main in Finder or Explorer. Download the whole repository once.

If you previously downloaded a ZIP and need an update, download the latest archive and extract it into a separate directory. Do not overwrite local settings or data. `git pull` does not apply to a ZIP copy.

# 2. Install and start Proxy

Proxy has no graphical installer or start interface. [Option A](#21-option-a--finderexplorer-preparation-and-browser-verification-no-graphical-installer) describes graphical preparation and verification only. **Choose exactly one actual installation method: [B — launch file](#22-option-b--proxy-installation-and-start-files) or [C — manual installation and commands](#23-option-c--manual-installation-and-commands-to-start-proxy). Do not run both.**

## 2.1. Option A — Finder/Explorer preparation and browser verification (no graphical installer)

There is no standalone graphical installer or launch UI. Open the downloaded repository using Finder or Explorer. For a fresh installation choose B or C. Use the browser health endpoint to verify the proxy. Use your trusted browser UI only after the proxy starts.

## 2.2. Option B — Proxy installation and start files

For an interactive origin prompt, double-click `proxy-interactive-start-mac.command` (Finder) or `proxy-interactive-start-win.cmd` (Explorer). Enter an explicitly approved origin or leave it empty for loopback origins only.

**macOS (Apple Silicon and Intel):** download/clone the complete repository and double-click `proxy/proxy-start-mac.command`. If executable permissions were lost when downloading a ZIP, run `sh proxy/proxy-start-mac.command` in Terminal from the repository root. No Homebrew or administrator password is needed. Automatic installation of Node.js 24 requires macOS 13.5+, as specified in [Node.js platform requirements](https://github.com/nodejs/node/blob/v24.22.3/BUILDING.md#platform-list). Older systems need a compatible preinstalled Node.js 22+ or an OS update.

**macOS Gatekeeper / Finder troubleshooting:** if macOS cannot verify the downloaded launcher, dismiss the warning. Only after verifying the repository source and script contents, use Apple menu → System Settings → Privacy & Security → Open Anyway, if available, and confirm the exception for that file. See [Apple's instructions](https://support.apple.com/en-us/102445). Alternatively, from the repository root, run the reviewed interactive script explicitly using the system shell:

```bash
/bin/sh proxy/proxy-interactive-start-mac.command
```

This does not require the executable bit. If the ZIP extraction lost that bit, restore it using `chmod +x proxy/proxy-interactive-start-mac.command`. Do not disable Gatekeeper, recursively remove quarantine attributes or run the proxy with sudo. Do not run files reported as malicious or damaged; contact your administrator if managed-device policy prevents execution.

**Windows:** double-click `proxy/proxy-start-win.cmd`. It opens the PowerShell helper in a separate console window and returns immediately to the caller, so a project launcher can continue starting other services. Options are forwarded. The proxy console remains open after the helper exits so diagnostics stay visible; close it when finished.

**Linux:** run `sh proxy/proxy-start-unix.sh`.

Each entry point checks the proxy script and Node.js 22+. If a compatible Node.js is installed, it uses it. Otherwise it checks download/extraction/checksum utilities, reports the missing runtime, architecture, approximate download and disk sizes, and asks `Install ...? [Y/n]`. Press Enter to install, or type `n` to cancel. No runtime archive is downloaded before consent. The launcher downloads Node.js 24.22.3 from [the official release](https://nodejs.org/en/blog/release/v24.22.3/), checks SHA-256 against the official HTTPS checksum file, and extracts it into `proxy/.proxy-runtime/node`. This does not install a system package or change PATH. Later launches reuse it without downloading. macOS/Linux downloads are approximately 55–65 MB (250 MB free disk space); Windows downloads approximately 35–45 MB (200 MB free). Internet access is needed only when installing. The source launcher needs no npm packages.

Options are forwarded, for example `sh proxy/proxy-start-unix.sh --allow-origin https://client.example` or `proxy\proxy-start-win.cmd --allow-origin https://client.example`. Run these commands locally on the computer hosting the proxy. For unattended execution, provision Node.js first; absence of interactive approval stops installation.

Alternatively use a platform-matching executable from successful CI artifacts, such as `universal-http-proxy-win32-x64.exe`, without Node.js.

The console prints the active proxy URL, typically:

`http://localhost:8080`

The name describes a general HTTP relay. The supplied launcher can run on a laptop or server, but this version deliberately binds to loopback. A browser on a different computer cannot reach it directly. Public hosting needs a separately designed authenticated HTTPS ingress and deployment configuration; changing the name does not enable that mode.

The port falls back to the next available port in a short range if 8080 is occupied. Stop with Ctrl+C. Do not close the terminal while using the proxy.

## 2.3. Option C — Manual installation and commands to start Proxy

If you prefer not to use the launch files, download the supported Node.js LTS (22+) from https://nodejs.org/en/download, install the macOS .pkg or Windows .msi for your architecture, then open a fresh terminal. From the repository root:

```bash
node --version
cd proxy
node src/proxy-cli.js --allow-origin https://client.example
```

Expect Node.js 22+ and the local proxy URL. No npm install is required. Use only a trusted explicitly selected origin, or omit the option for loopback browser origins only. Open the reported URL's /health in a browser to verify startup. Stop with Ctrl+C.

# 3. How it works

- Any trusted browser client chooses **per request** whether to use the proxy.
- With Proxy OFF, the browser accesses the original URL unchanged.
- With Proxy ON, the browser sends the original method, headers and body to `http://localhost:8080/proxy` and places the original complete URL in `X-Proxy-Target-URL`.
- The proxy validates origin, destination and DNS, then makes the outbound request and returns status, headers and a streamed body.
- Loopback and private network targets are intentionally blocked (SSRF protection). This is designed for external APIs, not for localhost webhooks.

Example browser request:

```js
const result = await fetch('http://localhost:8080/proxy', {
  method: 'GET',
  headers: {
    'X-Proxy-Target-URL': 'https://example.com/api?x=1&x=2',
    'Accept': 'application/json'
  },
  credentials: 'omit'
});
```

Run `curl http://localhost:8080/health` to verify startup. To authorize `https://client.example`, launch `node src/proxy-cli.js --allow-origin https://client.example`. The `--allow-origin` option is repeatable and `PROXY_ALLOWED_ORIGINS` supports a comma-separated list. The `/proxy` endpoint requires an approved browser Origin (curl is not authorized by default). By default exact HTTP(S) loopback browser origins (localhost, 127.0.0.1 and [::1]) on any port are allowed. Lookalike hosts, paths and credentials are rejected. Explicitly authorize other websites using `--allow-origin` or `PROXY_ALLOWED_ORIGINS`. Startup lists additional exact browser origins only when explicitly configured; it does not list fixed development ports.

For a curl smoke test to an external public endpoint after starting with `--allow-origin https://client.example`:

```bash
curl -i 'http://localhost:8080/proxy' -H 'Origin: https://client.example' -H 'X-Proxy-Target-URL: https://example.com/'
```

# 4. API contract

`GET /health` returns `{"status":"ok","service":"universal-http-proxy","version":"1.0.0"}`.

`GET|POST|PUT|PATCH|DELETE|HEAD /proxy` uses the full target URL supplied in `X-Proxy-Target-URL`. The browser can only send the request headers allowed by Fetch. Transport-specific and hop-by-hop headers are not forwarded. Request and response bodies are passed as streams; response HTTP status is preserved. Upstream 4xx/5xx are not transformed into proxy errors. The proxy does not persist or log credentials.

Proxy-generated errors use `{"error":{"code":"...","message":"...","requestId":"..."}}` with a suitable HTTP status. Redirects are followed after validating each destination; redirects requiring replay of a streaming body are rejected. Credential headers are removed on cross-origin redirects.

SSE (text/event-stream), JSON, multipart/form-data, binary downloads, headers and query parameters are supported. Cookies and browser credentials are deliberately unsupported. For SSE use Fetch streams instead of EventSource, because the target URL must be supplied as a header.

# 5. Security boundaries

- Listener binds to `127.0.0.1` only.
- Strict Host and Origin allowlists.
- Only HTTP and HTTPS upstream URLs.
- Private, loopback, link-local, special-purpose and metadata IP destinations are blocked, including IPv6.
- DNS results are validated and the actual network connection is pinned to a validated IP to prevent DNS rebinding.
- Redirect destinations are validated again.
- No arbitrary system file access, tunnelling, HTTP CONNECT or WebSocket support.
- No API keys or request/response bodies are stored in the proxy.

**Privacy:** browser JavaScript still knows any API key entered in the browser UI. A proxy does not make a client-side secret confidential from the originating website.

# 6. Troubleshooting — problems and limitations

- **Browser reports CORS / Browser network-access:** check DevTools Network. Modern browsers may ask you to allow a public HTTPS site access to `localhost`. Grant access only to trusted websites. HTTP localhost works in many browsers but is not universally guaranteed.
- **Proxy not reachable:** check the console, active port and `/health`. If the port changed, update the proxy URL in your client application.
- **External 401/403:** verify provider credentials. Provider authentication is not bypassed.
- **Private destination blocked:** this is intentional. Do not disable browser security to work around it.
- **TLS failure:** the outbound server certificate must be trusted; TLS verification is never disabled.
- **EXE warned about by SmartScreen:** unsigned community executables may trigger prompts. Do not disable OS security; use the source launcher when uncertain.

Development: `cd proxy && npm test`. Building a platform executable: `npm install && npm run build:sea`, using Node 22 SEA, esbuild and postject. Build on each target operating system; binaries are not cross-compiled by the script. CI smoke-tests each executable's `--version` invocation, but tests in real browsers remain required.

HTTPS for localhost is not part of this version. Docker is not required or included.

Launcher verification: `npm test` covers the Windows entry point on Windows and offline Unix installation fixtures on Unix. From Git Bash on Windows, run `sh proxy/test/proxy-launcher-test.sh` from the repository root. Fixtures cover Apple Silicon/Intel archive selection, paths with spaces, refusal/EOF without downloads, Enter acceptance, runtime reuse and corrupt checksums. CI includes native `macos-15` (Apple Silicon) and `macos-15-intel` jobs, including actual runtime downloads and executable smoke checks. A configured CI job is not evidence of a completed run; Finder and OS security dialogs also require manual Mac verification.

## 6.1. Diagnostic logs

Launchers save logs to `proxy/logs/proxy.log` and print the absolute path. Direct CLI runs use `logs/proxy.log` relative to the working directory; override with `PROXY_LOG_PATH`. Events also appear in the console. On startup a file larger than 5 MiB moves to `.log.1`; one previous file is retained. Logs can grow during a long session.

Requests record ID, endpoint category, method, status, duration, completion flag and proxy error code. Match `X-Proxy-Request-ID` in DevTools. Headers, target URLs, query strings and bodies are omitted. An unwritable log path prevents startup with a console error.

Windows live view from the repository root: `Get-Content ./proxy/logs/proxy.log -Tail 30 -Wait`. macOS: `tail -f proxy/logs/proxy.log`.

If the proxy log shows `originAllowed:false` or `PROXY_ORIGIN_FORBIDDEN` on `/health` (older builds may log HTTP 200), the proxy is running but the browser origin is not approved. Opening /health directly can still succeed because that navigation does not send an Origin. Stop the old proxy with Ctrl+C and restart using the interactive launcher or `--allow-origin https://client.example`, substituting the exact trusted site's origin (without a path or trailing slash). Verify that startup lists the approved origin, then check the connection again in the browser. Do not disable browser security or allow arbitrary origins. If startup prints 8081 or higher, another process owns 8080: stop the old instance or use the printed URL in the client.
