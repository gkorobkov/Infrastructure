# Table of contents

- [1. Download Infrastructure](#1-download-infrastructure)
  - [1.1. Option A — Git](#11-option-a--git)
  - [1.2. Option B — ZIP](#12-option-b--zip)
- [2. Prepare Docker Desktop](#2-prepare-docker-desktop)
- [3. Install and start n8n](#3-install-and-start-n8n)
  - [3.1. Option A — Install and start n8n through Docker Desktop UI](#31-option-a--install-and-start-n8n-through-docker-desktop-ui)
  - [3.2. Option B — n8n installation and start file](#32-option-b--n8n-installation-and-start-file)
    - [3.2.1. macOS](#321-macos)
    - [3.2.2. Windows 11](#322-windows-11)
      - [3.2.2.1. First-run Windows prompts](#3221-first-run-windows-prompts)
  - [3.3. Option C — Manual commands to install and start n8n](#33-option-c--manual-commands-to-install-and-start-n8n)
- [4. Verify, stop and run again](#4-verify-stop-and-run-again)
- [5. Settings](#5-settings)
- [6. Files and verification](#6-files-and-verification)
- [7. Planned work](#7-planned-work)
- [8. Local storage and backups](#8-local-storage-and-backups)
- [9. Optional step — Connect Qdrant to n8n](#9-optional-step--connect-qdrant-to-n8n)
- [10. Troubleshooting](#10-troubleshooting)

<a name="local-n8n-installation-and-operation"></a>

**Local n8n installation and operation**

[Russian setup guide](README_n8n_Setup_ru.md)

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

# 2. Prepare Docker Desktop

Install [Docker Desktop](../Docker/README_Docker_Setup_ru.md) for your OS and complete onboarding. Reuse an existing installation. The setup files can also assist with missing prerequisites.

# 3. Install and start n8n

**Choose only one installation method (A, B or C). Do not run all three.**

- [Option A — Docker Desktop UI (standalone container)](#31-option-a--install-and-start-n8n-through-docker-desktop-ui).
- [Option B — installation and start file (Compose stack with configurable task runner)](#32-option-b--n8n-installation-and-start-file).
- [Option C — manual Docker Compose commands](#33-option-c--manual-commands-to-install-and-start-n8n).

After successful startup, proceed to verification.

## 3.1. Option A — Install and start n8n through Docker Desktop UI

For a fresh, standalone installation, open Docker Desktop, find n8nio/n8n using image search, select the tag from .env.example, pull it, then choose Images → Local → Run → Optional settings. Use container name n8n-ui, host port 5678 for container port 5678/tcp, a persistent absolute host data directory mounted at /home/node/.n8n, and separate environment entries TZ and GENERIC_TIMEZONE (for example Europe/Moscow), plus N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS=true. Use an empty component-local .vlm_data folder if available, or a standalone folder outside the Git repository, and keep the data directory and generated key together.

After Run, inspect the published port in the Containers view. HostIp `0.0.0.0` or `::` is normal for default Docker Desktop publishing; `127.0.0.1` or `::1` restricts access to loopback. Prefer the launcher for explicit local-only binding and do not expose n8n to untrusted networks without appropriate protection. Open http://localhost:5678/, create the owner account, and verify readiness. For an existing deployment, use Containers → Start/Stop and Logs.

This UI option runs a standalone n8n container, not the full external task runner stack. Do not share its database with a running Compose instance or reuse the port simultaneously. Preserve the original encryption key and migrate backed-up data into n8n/.vlm_data when switching to the repository Compose stack. For the full environment use the launcher below. See [Docker Images](https://docs.docker.com/desktop/use-desktop/images/).

## 3.2. Option B — n8n installation and start file

Choose your OS only: [macOS](#321-macos) or [Windows 11](#322-windows-11).

### 3.2.1. macOS

Use `n8n-docker-compose-deploy-mac.command` in Finder or run the following from the repository root in Terminal:

```bash
bash n8n/n8n-docker-compose-deploy-mac.sh
```

For Finder, first allow execution once in Terminal:

```bash
chmod +x n8n/n8n-docker-compose-deploy-mac.command
```

Keep all files together. The launcher uses macOS's built-in Bash and supports Intel and Apple silicon through Docker Desktop's native image selection. It starts Docker Desktop, waits for its Linux engine, validates Compose, pulls the configured images, starts n8n in the selected runner mode, waits for HTTP readiness and opens `http://localhost:5678/`. Set `N8N_OPEN_BROWSER=false` to skip browser opening. Create the owner account on the first visit.

If Docker is missing, the launcher asks before opening the official installation page. Install the download matching your processor, drag Docker to Applications, open it and complete onboarding, then rerun the launcher. Installation and license acceptance are interactive. See [Docker's macOS installation instructions and current requirements](https://docs.docker.com/desktop/setup/install/mac-install/). No Homebrew, WSL or PowerShell is required. The launcher supports Docker in `/Applications` or your user's `Applications` directory and always targets `desktop-linux`.

The Mac and Windows launchers share `.env.example`, `.env` and `n8n-compose-local.yaml`. Windows-only env settings are ignored on macOS. Existing encryption keys and runner tokens are preserved; exact `GENERATE_ON_FIRST_RUN` placeholders receive separate random secrets. Do not move an existing database without its original encryption key. The Mac launcher refuses to generate a replacement encryption key when `.vlm_data` is already populated. It accepts `N8N_DATA_PATH=./.vlm_data` or the legacy `./VLM_DATA` and rejects a symbolic link for that directory. There is no automatic storage migration.

Run these from any working directory using the actual path to the script:

```bash
bash n8n/n8n-docker-compose-deploy-mac.sh check  # Initialize/validate settings; no Docker startup
bash n8n/n8n-docker-compose-deploy-mac.sh status # Inspect Docker engine; no installation or startup
```

`check` creates `.env` if missing and resolves placeholders, so it changes local configuration. It does not render Compose. The Bash parser accepts `N8N_NAME=value` with optional enclosing quotes; it never executes shell expressions. Keep paths and values literal, without inline comments or variable expansion. The env file is saved with owner-only permissions. The UI binds to `127.0.0.1` only; a remote Docker context is rejected.

Use Ctrl+C to interrupt this launch. It does not stop Docker Desktop or containers already started. Use your configured `N8N_PROJECT_NAME` if changed. Rerun the launcher to start again. Back up `.env` and `.vlm_data` together with n8n stopped. If Docker times out, complete its onboarding; if n8n times out, inspect its container logs in Docker Desktop. If the port is occupied, change `N8N_PORT` in `.env`. The directory lock `.n8n_macos_lock` is removed on normal exit and Ctrl+C. After a power loss, remove that empty lock directory only after confirming no launcher from this directory is running. macOS has no `cancel` argument that terminates other processes.

Verification: `bash n8n/n8n-test-macos.sh` runs isolated configuration and mocked deployment checks without installing software or starting containers. Real macOS installation, Finder permissions, Docker onboarding and native container execution still require testing on a Mac.

### 3.2.2. Windows 11

**Double-click `n8n-docker-compose-deploy-win.cmd`.** Keep the other files in the same `n8n` directory. You do not need a server, domain, Kubernetes, PostgreSQL, or manually generated passwords for this local setup.

The launcher checks Windows and virtualization, prepares WSL when necessary, installs Docker Desktop if it is missing, starts its Linux engine, and deploys n8n with the selected runner mode. It creates `.env` and generates separate encryption/token values automatically. The browser opens after the readiness check succeeds:

Before each command, the console prints `Goal:` with a short explanation and `RUN:` with the actual executable and arguments. This covers system checks, administrator setup, WSL, installer download/signature verification, Docker startup, Compose validation/deployment, readiness testing and browser launch. Passwords and tokens are not included in these command lines. Native progress bars remain visible.

**[http://localhost:5678/](http://localhost:5678/)**

Create the n8n owner account in the browser on the first run. Docker Desktop does not need a Docker Hub login just to run this public-image stack; complete any required agreement screen in the Docker Desktop window.

#### 3.2.2.1. First-run Windows prompts

- Approve the Windows UAC prompt if WSL components need enabling. An administrator account/administrator credentials are required for that Windows operation.
- After UAC approval, a visible Administrator window shows Windows/WSL setup. WSL install/update runs directly in that console, preserving WSL's native percentage bar. A sufficiently recent WSL version is reused without updating. Docker Desktop installation uses its visible installer window, and Docker Compose runs directly in the original console with its native progress display. Timer messages are disabled for these operations.
- If a restart is required, save your work and restart Windows yourself. The launcher registers one continuation under your current user's `RunOnce` settings, so deployment resumes after the next login. Keep this folder in its current location until setup finishes. The script never forces an immediate restart.
- Docker Desktop may show its first-run agreement. Accept it to continue if you agree; the launcher waits for the engine. It does not accept Docker's license on your behalf.
- Firmware virtualization must already be enabled in BIOS/UEFI. If it is disabled, the launcher stops with a message; software cannot enable that firmware setting automatically.

Use a Docker-supported Windows 11 release and at least 8 GB RAM. Internet access is needed to download Docker/WSL updates and container images. School device policies can block installation; ask the device administrator if Windows denies the operation.

For an already configured instance, you can also run the existing Windows file from a terminal:

Double-click is sufficient. If you prefer Windows PowerShell, run the following from the `n8n` directory. All settings are loaded from `.env`; there are no values to replace in this command.

```powershell
# Windows 11 PowerShell.
.\n8n-docker-compose-deploy-win.cmd
# Expected: Local n8n is ready. Open: http://localhost:5678/
# If setup stops, read the displayed error and rerun the same launcher after resolving it.
```

The console stays open after errors. If Windows prerequisite preparation fails, see `.local-prerequisites.log` in this directory. If containers fail to start, the launcher prints their recent logs. When the engine wait times out, complete Docker Desktop's onboarding and launch the file again.

If another setup is running, the console prints a timestamped process snapshot and executable status/cancellation commands. PIDs can disappear after that snapshot: do not copy an old PID into taskkill. From the n8n directory, run `n8n-docker-compose-deploy-win.cmd status` to query current processes (approve UAC). If no setup exists now, the console says so and you can launch normally. To cancel a setup, run `n8n-docker-compose-deploy-win.cmd cancel`; it requests UAC, finds only prerequisite setup from this directory, and rechecks the process command and creation time before cancellation. Exited/reused PIDs and other copies are skipped. This cancels prerequisite work and its children but does not delete n8n data. Neither command installs Docker or changes Windows features. New Administrator windows are titled `n8n setup - Administrator - PID <number>`. The log command printed by the console is optional; no Task Manager search is required.

## 3.3. Option C — Manual commands to install and start n8n

Complete steps 1–2 and open the repository root for a fresh manual Compose deployment. Do not start a second instance if the UI or launcher method is already working.

Only for a new empty instance, prepare the configuration and generate two independent secrets.

macOS:

```bash
cd n8n
[ -f .env ] || cp .env.example .env
openssl rand -hex 32
openssl rand -hex 32
```

Windows PowerShell:

```powershell
cd n8n
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
try {
    1..2 | ForEach-Object {
        $bytes = New-Object byte[] 32
        $rng.GetBytes($bytes)
        [BitConverter]::ToString($bytes).Replace('-', '').ToLowerInvariant()
    }
} finally { $rng.Dispose() }
```

In a local editor, replace the exact GENERATE_ON_FIRST_RUN placeholders for N8N_ENCRYPTION_KEY and N8N_RUNNERS_AUTH_TOKEN with the two different values. Preserve existing settings and secrets; if .env.local exists, copy its original settings instead of the template. Never regenerate the encryption key of an existing database or disclose the values.

From the n8n directory (both platforms):

```bash
docker --context desktop-linux compose --env-file .env -f n8n-compose-local.yaml -p n8n-cmpsprj pull
docker --context desktop-linux compose --env-file .env -f n8n-compose-local.yaml -p n8n-cmpsprj up -d
docker --context desktop-linux compose --env-file .env -f n8n-compose-local.yaml -p n8n-cmpsprj ps
```

Use the configured project name if different. Wait for n8n_dcsvc to be healthy and, in external mode, runners_dcsvc to be running. Open http://localhost:5678/ and check /healthz/readiness. The manual path does not automate OS prerequisites.

# 4. Verify, stop and run again

For every option, open Docker Desktop → Containers, verify that n8n is running and open [readiness](http://localhost:5678/healthz/readiness) and [editor](http://localhost:5678/). For option A, use Start/Stop in Docker Desktop on n8n-ui. For B and C, check that n8n is healthy and, in external mode, that its runner is running. For options B and C, to stop the stack while retaining its data, run from the repository root:

```bash
cd n8n
docker --context desktop-linux compose --env-file .env -f n8n-compose-local.yaml -p n8n-cmpsprj down
```

Use your configured N8N_PROJECT_NAME if changed. For B, repeat the launch file; for C, repeat the Compose up command. Do not mix installation methods.

Double-click the same file again. The project name and data path stay the same, preserving workflows, credentials, the owner account and SQLite data. Keep `.env`: its encryption key is required for saved credentials. Keep the original encryption key. Do not copy unrelated server settings into this file.

The stack listens only on this PC's loopback interface. HTTP without a TLS certificate is used for this local learning instance. Internet services cannot call these localhost webhooks directly.

# 5. Settings

The launcher creates `.env` from `.env.example` on its first run; if `.env.local` exists, its existing configuration is copied instead to preserve keys and storage path. Change settings only in `.env`; it is ignored by Git.

On every deployment launch, the launcher checks for `.env` and copies `.env.example` only if the runtime file is missing. It then checks every `N8N_*` variable in `.env`: an exact, case-sensitive `GENERATE_ON_FIRST_RUN` value (also accepted in single or double quotes) is replaced with an independent cryptographically random 32-byte secret encoded as 64 hexadecimal characters. This also resolves placeholders in an existing file. Existing values, including the encryption key, are preserved; comments and values containing the marker as only part of their text are left unchanged. Subsequent launches reuse the saved secrets. Never reset the encryption key for an existing installation.

| Setting | Default / effect |
| --- | --- |
| `N8N_PORT` | `5678`; change if another application occupies the port |
| `N8N_OPEN_BROWSER` | `true`; opens the UI automatically when ready |
| `N8N_RUNNERS_MODE` | `external` (default, two containers) or `internal` (one container) |
| `N8N_VERSION` | Exact version for the selected images by default. OS launchers also accept `latest`. |
| `N8N_TIMEZONE` | `Europe/Moscow`; scheduled workflow timezone |
| `N8N_PROJECT_NAME` | `n8n-cmpsprj`; keep unchanged to reuse existing data |
| `N8N_DOCKER_TIMEOUT_SECONDS` | `600`; wait for Docker Desktop/onboarding |
| `N8N_STARTUP_TIMEOUT_SECONDS` | `240`; wait for n8n |

When changing `N8N_PORT`, the launcher prints and opens the new URL automatically. `N8N_HOST` stays `127.0.0.1`; the script rejects public listening addresses. It explicitly targets Docker Desktop's `desktop-linux` context, even if a different Docker context is currently selected.

**Choose the runner mode**

Set `N8N_RUNNERS_MODE` in `.env`. Keep both `n8n-runners-*.yaml` files next to the Compose files.

- `external` (also used if omitted) runs JavaScript and Python Code tasks in a separate container with the same version as n8n. Keep the runner token for this mode.
- `internal` runs JavaScript in a child process inside n8n. Use it only with trusted workflows and no sensitive data. The standard image used here lacks Python. [Internal mode is deprecated from n8n 3.0](https://docs.n8n.io/hosting/configuration/task-runners/).

Rerun the OS launcher to apply a change. After n8n is ready in internal mode, it removes only this project's previous runner container. The local image, data directory and saved token remain available. Set `external` and rerun to restore the runner. For manual Compose, run the [stop command](#4-verify-stop-and-run-again) with the old settings before switching modes, then start with the new settings.

**Check for stable n8n updates**

1. Before moving from 2.x to 3.x, open **Settings → Migration Report** in n8n 2.x and resolve [compatibility issues](https://docs.n8n.io/changelog/v30-migration-tool.md). Stop the Compose project for a consistent SQLite backup. Save `.env` (or the existing `.env.local`) and the entire directory specified by `N8N_DATA_PATH`, including legacy `./VLM_DATA` if used.
2. If only `.env.local` exists, copy it to `.env`. Set `N8N_VERSION=latest` in `.env` and keep the original paths and secrets. Run [the macOS launcher](n8n-docker-compose-deploy-mac.command) or [the Windows launcher](n8n-docker-compose-deploy-win.cmd). For manual Compose commands, use an exact version. They bypass the launcher's checks and prompt.
3. Each deployment with `latest` uses Docker Buildx to read the stable tag and verify the exact n8n image and, in external mode, its matching runner image for the engine architecture. If verification fails or the local n8n version is newer, deployment stops. Check registry access or restore the installed version number in `.env` to skip this check.
4. Review the current and proposed versions. Enter `y` to deploy the selected images. Pressing Enter or declining exits without starting or replacing containers. If no container exists, the launcher also asks before installing. An already current version starts normally. The launcher passes the exact number to Compose for this run and keeps `latest` in `.env`.
5. Check [readiness](http://localhost:5678/healthz/readiness) and your workflows after startup. For a rollback after database migration, restore the matching pre-upgrade data, settings and image version together.

# 6. Files and verification

`n8n-docker-compose-deploy-win.cmd` is the entry point. It calls `n8n-docker-compose-deploy-win.ps1`, which uses `n8n-compose-local.yaml` and `.env`. SQLite data lives in the local `./.vlm_data` directory through an explicit bind mount at `/home/node/.n8n`. The local configuration stays in `.env`; no runtime server configuration is included in this repository.

The verification script checks configuration, generated-key stability, loopback restrictions, context restrictions and Compose rendering without installing software or starting containers:

```powershell
# Windows 11 PowerShell, from the n8n directory.
powershell -NoProfile -ExecutionPolicy Bypass -File .\n8n-test-local.ps1
# Expected: Local launcher checks passed; no software installed and no containers started.
# If a check fails, read the reported error to identify the configuration problem.
```

These checks do not exercise software installation, UAC prompts or Windows restarts. Those steps occur during first-run setup on Windows 11.

References: [Docker Desktop Windows installation and requirements](https://docs.docker.com/desktop/setup/install/windows-install/), [Microsoft WSL installation](https://learn.microsoft.com/windows/wsl/install).


# 7. Planned work

Local webhook configuration will be added separately. This directory does not yet contain a webhook tunnel or DNS configuration script.

# 8. Local storage and backups

The new default is ./.vlm_data; legacy ./VLM_DATA is still accepted. Move data manually only after stopping and backing up the stack.

Persistent storage uses an explicit bind mount from `N8N_DATA_PATH=./.vlm_data` to `/home/node/.n8n`. Relative paths resolve from the directory containing `n8n-compose-local.yaml`, even when launching from another directory. Keep the data directory and the original encryption key together when backing up or moving the installation. If an earlier deployment used a Docker-managed volume, copy its data into this directory with n8n stopped before starting with the bind mount; changing the mount alone does not transfer existing data.

<a name="9-connect-qdrant-to-n8n"></a>

# 9. Optional step — Connect Qdrant to n8n

Skip this section unless your workflow uses Qdrant. It is not required for installing or starting n8n.

If n8n runs in Docker Desktop on the same macOS or Windows computer as local Qdrant, first try `http://host.docker.internal:6333`. Verify that Qdrant is running by opening [its dashboard](http://localhost:6333/dashboard). In n8n, open or create Qdrant API credentials from the Qdrant Vector Store node, set **Qdrant URL** to that address and leave **API Key** empty if local authentication is disabled. Save and expect **Connection tested successfully**. If successful, no extra network configuration is needed.

If the test fails, use a [shared Docker network](../Qdrant/README_Qdrant_Setup_ru.md#312-вариант-2--подключение-через-общую-docker-сеть) and `http://qdrant_cntr:6333`. Use `http://localhost:6333` when n8n runs directly on the same host outside Docker. For cloud n8n, use Qdrant Cloud's endpoint and database API key instead. See the [complete connection instructions](../Qdrant/README_Qdrant_Setup_ru.md#3-необязательный-шаг--подключение-к-n8n).

# 10. Troubleshooting

If Docker is not ready, complete Docker Desktop onboarding. If the n8n port is occupied, adjust N8N_PORT in .env. Check container logs in Docker Desktop. Preserve the existing encryption key and data directory when resolving errors. See the [Russian setup guide](README_n8n_Setup_ru.md) for additional steps.
