# Table of contents

- [Repository Guidelines](#repository-guidelines)
  - [Project Structure & Module Organization](#project-structure--module-organization)
  - [Build, Test, and Development Commands](#build-test-and-development-commands)
  - [Coding Style & Naming Conventions](#coding-style--naming-conventions)
    - [Git line endings and direct API writes](#git-line-endings-and-direct-api-writes)
  - [Documentation Structure](#documentation-structure)
  - [Environment Variables and Persistent Storage](#environment-variables-and-persistent-storage)
  - [File Naming and Agent Communication](#file-naming-and-agent-communication)
  - [Universal HTTP Proxy](#universal-http-proxy)
  - [Installation and operation runbooks](#installation-and-operation-runbooks)
  - [Component-specific setup guides](#component-specific-setup-guides)
  - [UI-first installation and runtime configuration](#ui-first-installation-and-runtime-configuration)

# Repository Guidelines

Name local n8n Docker Compose deployment launchers `n8n-docker-compose-deploy-win.cmd` / `.ps1` for Windows and `n8n-docker-compose-deploy-mac.command` / `.sh` for macOS. The OS suffix replaces the previous `local` suffix for these launchers. Use .env and .env.example for local settings; update launcher references, resume commands, process identity checks, tests and documentation together when renaming.

macOS local n8n uses `n8n/n8n-docker-compose-deploy-mac.command` (Finder) and `n8n/n8n-docker-compose-deploy-mac.sh` (Bash 3.2 compatible, LF). Reuse the shared Compose file, `.env`, and `./.vlm_data`; never evaluate env files as shell code or regenerate an existing data directory's encryption key. macOS `status` queries the Docker engine, `check` initializes/validates configuration, and Ctrl+C interrupts the current launch without killing Docker or deleting data. Docker Desktop installation and license acceptance remain interactive. Verify on a real Mac before claiming native installation coverage.

## Project Structure & Module Organization

This repository currently contains a Windows 11 local n8n deployment. The CMD entry point invokes PowerShell. PowerShell loads `.env`, handles Windows/WSL and Docker Desktop prerequisites, and deploys `n8n-compose-local.yaml`. Compose runs n8n with persistent SQLite storage in the local ./.vlm_data bind mount and a separate task runner. Both containers share the configured exact n8n version. The local UI binds only to loopback.

The `.env.example` file is a public template. The launcher creates `.env`, generates independent secrets on first use, and preserves them on later runs. Do not copy runtime settings, logs or credentials into examples. Domain examples use `dns-server-name.ru`; descriptions use `User`, and example identifiers use `user-name`.

## Build, Test, and Development Commands

Use `n8n/n8n-docker-compose-deploy-win.cmd` to deploy. Its `status` argument inspects current prerequisite processes; its `cancel` argument explicitly cancels a verified setup from the same directory. These operations are distinct from configuration tests.

Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\n8n\n8n-test-local.ps1` from the repository root for verification. This script checks generated-key stability, unsafe configuration rejection, live output, shared logs and process identity without installing software or starting containers. It renders Compose configuration when a local Docker CLI is available. Clean Windows installation, UAC and restart behavior require separate VM testing.

## Coding Style & Naming Conventions

Use English for comments and console output by default; maintain documentation in English and Russian as described below, preserving existing language-specific exceptions. Keep executable scripts' descriptions, usage and concrete examples at the start. Show each external command and its purpose before execution using the existing `Goal:` and `RUN:` output helpers. Preserve direct-console execution where native percentage bars require it.

PowerShell uses strict mode and terminating errors. Preserve the existing handling of shared log files, process creation-time checks and directory-specific cancellation. Follow `.editorconfig` and `.gitattributes`: Windows launcher files use CRLF; shell scripts use LF. Do not replace an existing runtime encryption key while changing deployment behavior.

### Git line endings and direct API writes

- Store all tracked text in Git with LF, including `.cmd` and `.ps1`. The repository's `.gitattributes` is authoritative: checkout uses CRLF for Windows CMD and PowerShell scripts, and LF for other text. Binary files are not normalized. Follow `.editorconfig` in editors.
- GitHub MCP, REST/Git Data API and other direct blob writers bypass the local Git clean filters. Before creating or updating any text blob through these interfaces, convert CRLF to LF, including Windows scripts. Preserve the existing encoding and any required UTF-8 BOM; never decode/rewrite binary files as text or remove a BOM from Russian Windows PowerShell 5.1 scripts. Preserve executable modes and unrelated content. Do not send CRLF text directly to the repository.
- In a local checkout, before committing, run `git ls-files --eol` after staging and ensure no tracked text has `i/crlf` or `i/mixed`. For direct API commits, inspect the candidate blob bytes before writing and verify the resulting revision/CI; do not rely on worktree endings as evidence of index normalization.
- After introducing or correcting line-ending attributes, run `git add --renormalize .` in a clean local worktree, inspect staged changes and commit any necessary normalization separately from functional changes. Verify that only line endings changed, including preservation of BOMs. Do not stage unrelated user changes. Do not rewrite correctly normalized files unnecessarily.
- The repository-wide GitHub Actions workflow `check-line-endings.yml` runs on every push and pull request. Fix any reported non-normalized Git blobs rather than suppressing the check. A workflow file or a queued run is not proof of a successful run. Keep local verification results distinct from CI results.

Recommended optional per-clone settings: `git config --local core.autocrlf false` and `git config --local core.safecrlf true`. The explicit attributes determine checkout endings regardless of global autocrlf settings. The safecrlf setting is an additional local safeguard and may reject non-reversible conversions; review the reported file rather than bypassing safety indiscriminately.

## Documentation Structure

Keep tunnel architecture provider/client-neutral: use `Web UI https://service-name.ru` as a placeholder, allow any external client, and refer to the actual UI origin for CORS. Keep the architecture independent of any particular site. Do not hardcode, advertise or assume any specific website as a default proxy client.

Write README files for students and operators: describe the directory's purpose, system behavior, architecture, configuration, command examples and operational runbooks. Keep agent instructions, repository editing conventions and reminders about past agent mistakes in `AGENTS.md`, not in README files.

For `tunnels`, follow the Russian-language specification: user-facing documentation and messages are in Russian and address the user without the word "student". Keep exactly three provider launch scripts under `tunnels` (separate selector entry points may delegate to them), named `tunnels-start-cloudflare.ps1`, `tunnels-start-ngrok.ps1` and `tunnels-start-localtunnel.ps1`, with shared helpers as needed. Use UTF-8 with BOM for Russian PowerShell files so Windows PowerShell 5.1 decodes them correctly; use CRLF in the checked-out Windows files and normalized LF in Git. Only publish loopback HTTP services, require consent for dependency installation/downloads, do not send webhook POST automatically, do not change application/provider configurations, and terminate only processes owned by the current launch. Keep authtokens out of arguments, logs and repository files. Use `tunnels/README_tunnels_Setup_ru.md` for the central Russian setup runbook.

Keep the root `README.md` as a stable directory index. For each project directory, use a heading matching its directory name, a short general description and a relative link to its own documentation. Update the root index only when directories, their purpose or documentation links change.

Keep installation, configuration, commands, troubleshooting, verification and planned work in the corresponding project directory. Name new or migrated service README files `README_<Software>.md` (English, e.g. `README_Qdrant.md`) and `README_<Software>_ru.md` (Russian). Keep root `README.md` as the English index and `README_ru.md` as the Russian index. Maintain both language versions as the target standard; preserve existing English and Russian documents and create missing language versions only when requested during migration. Update all links when renaming documentation.

## Environment Variables and Persistent Storage

Start service-specific variables in every env file (including ignored runtime files and public templates) with a short service prefix, such as `N8N_`. Place the service name only at the beginning: use `N8N_PROJECT_NAME` and `N8N_VERSION`. Do not include environment names such as LOCAL in variable names. Use identical variable names across env files; use `.env` as runtime configuration and `.env.example` as sanitized template. Update scripts, Compose interpolation, tests and documentation together when renaming variables, preserving runtime values and existing encryption keys. Keep container environment names required by upstream applications unchanged.

Declare all persistent mounts explicitly as bind mounts with `type`, `source` and `target`. Store their data inside the corresponding project directory, relative to its Compose file, regardless of the terminal's working directory. For n8n, use `N8N_DATA_PATH=./.vlm_data` mounted at `/home/node/.n8n`. Do not use anonymous volumes or Docker-managed named volumes for persistent project data. Exclude data directories from Git. Preserve existing data and document any storage migration; changing a mount does not migrate data automatically.

## File Naming and Agent Communication

Name command files `<software>[-<short-tool-or-method>]-<action>-<os>.<extension>`, lowercase and hyphen-separated. Omit the method when unnecessary. Examples: `qdrant-check-win.cmd`, `qdrant-dck-cmps-up-win.cmd`, `qdrant-dck-cmps-down-win.cmd`, `qdrant-dck-cmps-up-mac.command`. Use `win`, `mac`, or `linux` as OS suffixes. README files alone use underscores under the README convention above. Preserve conventional discovery/configuration filenames (root README.md, AGENTS.md, docker-compose.yml, environment files, etc.). Apply the new naming scheme to Qdrant first; migrate other directories only when explicitly requested. Update all references, process identity checks, tests and documentation together.

Record new or changed repository rules and persistent user preferences in `AGENTS.md` as part of the task. Explicitly tell the user in your response that you updated `AGENTS.md` and which rules you recorded. Also state which MCP server you use for the task, including Serena, and distinguish actual MCP operations from local shell commands and browser tools. Use Serena first for code search, navigation, semantic analysis and supported edits; read its initial instructions and `global/user_preferences/serena` memory before first use. If Serena is unavailable, check the connection, attempt to restore it and report any remaining limitation.

Do not rename, move or replace a CMD launcher while it is executing, including while it waits at `pause`. Let the user finish the running launcher before renaming it: cmd.exe reads subsequent commands from the batch file and can report `The batch file cannot be found.` if the file disappears. Launch the new filename afterward. Discard intentionally unused PowerShell command output with `$null = ...` instead of assigning an unread variable; preserve result objects when their exit code or output is used.

## Universal HTTP Proxy

Use Universal HTTP Proxy and universal-http-proxy in product names, package identifiers, health responses, executable artifacts and CI. Do not qualify the general solution as Local; use local only when describing commands run on the user's computer. Preserve technical localhost/.local address checks and loopback/SSRF restrictions. Prioritize macOS Apple Silicon and Intel: keep launchers POSIX/Bash 3.2 compatible and provide a Finder .command entry point. A single OS entry point must check components, report present/missing status, offer required dependency installation with approximate download/disk sizes and [Y/n] (Enter accepts), and stop on refusal. Download runtime archives only after consent; prefer a private verified runtime without administrator access or system PATH changes. Cover launcher behavior and both Mac architectures in CI; distinguish simulated checks from actual native Mac results.

The `proxy/` directory is a provider-neutral, loopback-only browser HTTP proxy. Keep `proxy/src` independent of every particular UI, website and named external API; the client sends the Original URL in `X-Proxy-Target-URL`. Maintain exact Origin/Host checks, public-address-only DNS pinning and per-redirect validation. Never remove SSRF protections or log API keys, request bodies, response bodies or query secrets for debugging. No Docker, YAML configuration, certificate setup or web dashboard for the initial user scenario. Use the service prefix and lowercase hyphen-separated names in new service files. The main runbook is `proxy/README_proxy.md`; update it and its tests whenever behavior changes. Run `cd proxy && npm test` before committing proxy changes. Build executable artifacts only on their target operating systems and never claim an unverified binary is usable.
The generic HTTP proxy must not mention, bundle, or preauthorize named third-party client websites. Public web origins are explicitly approved through repeatable `--allow-origin` or `PROXY_ALLOWED_ORIGINS`; default origins are loopback development sites only. Keep executable names, package identifiers, logs, API service IDs, examples and CI artifacts generic.

Use hyphens (-) as the default word separator in project-specific filenames except README files, which use underscores as specified above. Preserve conventional discovery filenames, environment variable names and existing persistent data directory names. Update references, import paths, glob patterns, process identity checks, commands and documentation together when renaming files.

Proxy defaults must support exact HTTP(S) loopback browser origins (localhost, 127.0.0.1 and [::1]) on arbitrary ports, rejecting lookalike hosts and non-origin URLs. Keep public origins explicitly approved. CLI launches must persist diagnostic logs by default, print their path and record request IDs/status/error codes without headers, target URLs, query strings or bodies.

Do not prepopulate or print fixed loopback development origins for the proxy. Show the additional exact browser origins section only when origins are explicitly configured.

## Installation and operation runbooks

Provide one launch file per OS where supported. Document common prerequisites first (download Infrastructure once, then required dependencies). For downloads, show Git clone first and ZIP second; choose one. Group alternative installation methods under a single numbered installation/start section; preserve existing data and explain differences between standalone and Compose deployments.

## Component-specific setup guides

Keep user-facing installation guides separate by software, in the corresponding component directory. Use `README_<Software>_Setup_ru.md` for Russian setup guides and `README_<Software>_Setup.md` for English setup guides when created; use the exact established software casing (e.g. Qdrant, Docker, n8n, proxy). The root English and Russian README files remain concise indexes and link to individual setup guides. Put Docker installation only in Docker/README_Docker_Setup_ru.md (link to it from dependent components), and explain that Docker is needed only for local containerized software. Most AI Agents Lab users use Macs: present macOS first (Apple Silicon and Intel), then Windows. Keep existing technical English runbooks and Russian instructions, and avoid duplicating whole setup procedures. Preserve old published documentation paths as short navigation pages when splitting existing guides. Course-specific client origins may appear only as explicitly selected examples in user-facing setup guides, never as defaults or in generic proxy runtime code.

## UI-first installation and runtime configuration

For all setup guides (RU/EN), use hierarchical decimal numbering matching Markdown heading levels. Put shared preparation first: download Infrastructure (skip if already downloaded), then dependencies. Under one parent “Install and start <software>” section, state **choose only one available option, not all** and nest A — installation through the named graphical interface, B — installation/start file, C — manual installation and commands (e.g. 1.3.1–1.3.3). Name the actual UI (Docker Desktop, OS installer, cloud console, browser), not just “UI”. Show fresh installation, startup, settings and expected result, not only restarting an existing app. If no GUI can install/start the component, mark A unavailable and tell users to choose B or C. Link every listed alternative (deployment, download, installation, OS) to its exact subsection or destination. For OS-specific steps use separate paragraphs, condition first (e.g. «Для macOS: в Finder…», «Для Windows: в Проводнике…»), macOS before Windows. Keep common prerequisite setup in its own section; if already completed, do not send users through it again. Distinguish OS choices from installation choices. Name the exact menu path, including Docker Desktop → Docker Hub for image discovery where available. Keep common verification/stop and Troubleshooting outside the alternative installation subsections. Preserve security, credentials, data and existing configuration; explain differences and migration risks between methods. For verification through another application's UI, inspect actual source or current interface for exact field/button names and expected results. For illustrated guides, add a few verified real screenshots immediately after relevant steps; prefer official sources, cite each source, and clearly label different products, sample values or UI versions. Never substitute generated mockups for real screenshots or show credentials. Update links and verify the numbered hierarchy before committing.

Each containerized component has its own .env.example and .env. Startup copies .env.example only if .env is absent, never overwriting runtime values or secrets. n8n first copies legacy .env.local if it exists, preserving its key and path. Default persistent bind mount source is ./.vlm_data inside the component directory; exclude .vlm_data and legacy data directories from Git. Existing n8n ./VLM_DATA remains valid; existing Qdrant ./Data may be specified in .env. Do not start/stop containers or move user data as part of repository edits. Changing the path requires manual backup/migration and user-controlled restart. Never generate a replacement n8n encryption key for existing data. The Windows tunnel implementation uses Windows-specific process management. macOS has a separate native foreground-client menu; document its narrower verification coverage.

For README naming audits, migrate legacy `<software>-readme.md` files to `README_<Software>.md` for English technical documentation or `README_<Software>_Setup_ru.md` for Russian setup guides, retaining the exact established software casing and updating all references. The existing Qdrant-and-Proxy-Setup.md is a legacy navigation page, not a component README.

For the tunnel selector comparison, retain the number-based `tunnels-select-start-win.cmd` with Enter confirmation and provide `tunnels-menu-start-win.cmd` with its PowerShell helper as an alternative. Arrow-key menus must require explicit confirmation before publishing, default to the non-publishing choice, and delegate all provider operations to the existing three launch scripts without bypassing consent or safety checks.

Use a separate Bash 3.2-compatible Finder launcher `tunnels-menu-start-mac.command` for macOS (Intel and Apple Silicon). Require explicit publication and dependency-installation consent; default to no publication, use only a loopback target and foreground provider processes, never write ngrok tokens or change existing provider profiles. Keep Windows arrow-key and numeric menus independent; both delegate to the original Windows provider scripts. Do not claim identical URL extraction or diagnostics across OSes until implemented and tested.

Use concise, action-specific section headings in all Markdown guides, in the document's existing language. Russian examples: «Файл запуска Qdrant», «Файл проверки Docker», «Файлы запуска и остановки», «Команды для установки n8n», «Команды для проверки Proxy». English examples: “Qdrant start file”, “Commands to check Docker”. Avoid generic headings describing the format rather than the operation (such as “Single launcher file” or “Separate commands”); preserve A (named GUI) → B (operation file) → C (manual commands) within the shared installation section, followed by common verification and Troubleshooting and update heading anchors and table-of-contents links when renaming headings.
