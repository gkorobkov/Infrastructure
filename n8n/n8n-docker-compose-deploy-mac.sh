#!/bin/bash
# Deploy local n8n and its task runner on macOS (Intel or Apple silicon).
# Usage: bash n8n-docker-compose-deploy-mac.sh [check|status]
# Example: bash ~/Infrastructure/n8n/n8n-docker-compose-deploy-mac.sh
# check validates configuration only; status queries Docker without starting it.
# Set N8N_RUNNERS_MODE=internal for one container or external (default) for a separate runner.
# Set N8N_VERSION=latest in .env to check for a stable update and confirm it before deployment.
set -eo pipefail
umask 077

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
run() {
    local purpose=$1; shift
    printf 'Goal: %s\nRUN:' "$purpose"
    printf ' %q' "$@"
    printf '\n'
    "$@"
}
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
cd -- "$root"
mode=${1:-deploy}
[[ $# -le 1 ]] || fail 'Usage: n8n-docker-compose-deploy-mac.sh [check|status]'
case "$mode" in deploy|check|status) ;; *) fail 'Usage: n8n-docker-compose-deploy-mac.sh [check|status]; use Ctrl+C to interrupt this launch.' ;; esac
[[ $(run 'Identify the operating system.' uname -s | tail -n 1) == Darwin ]] || fail 'This launcher requires macOS.'
# Finder may not inherit the terminal PATH; use Docker Desktop bundled tools.
export PATH="/Applications/Docker.app/Contents/Resources/bin:$HOME/Applications/Docker.app/Contents/Resources/bin:$HOME/.docker/bin:$PATH"
env_file="$root/.env"
compose_file="$root/n8n-compose-local.yaml"

if [[ $mode == status ]]; then
    command -v docker >/dev/null || fail 'Docker CLI not found. Install Docker Desktop.'
    run 'Inspect the local Docker Desktop engine without starting it.' docker --context desktop-linux info
    exit
fi

# Atomic directory creation prevents concurrent launches from rewriting secrets.
run 'Lock configuration initialization for this directory.' mkdir "$root/.n8n_macos_lock" || fail 'Another launch is active. If interrupted by a power loss, remove .n8n_macos_lock after checking no launcher is running.'
temp_file=''
cleanup() {
    [[ -z $temp_file ]] || rm -f -- "$temp_file"
    rmdir -- "$root/.n8n_macos_lock"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
[[ ! -L $env_file ]] || fail '.env must not be a symbolic link.'
if [[ ! -f $env_file ]]; then
    if [[ -f "$root/.env.local" ]]; then
        [[ ! -L "$root/.env.local" ]] || fail 'Legacy .env.local must not be a symbolic link.'
        run 'Preserve existing local settings and keys in .env.' cp -- "$root/.env.local" "$env_file"
    else
        run 'Create local settings from the public template.' cp -- "$root/.env.example" "$env_file"
    fi
fi

# Parse data, never source/eval an env file. Accept simple quoted values and CRLF.
export N8N_RUNNERS_MODE=external
unset N8N_RUNNERS_AUTH_TOKEN
keys=(); values=()
while IFS= read -r line || [[ -n $line ]]; do
    line=${line%$'\r'}
    [[ $line =~ ^[[:space:]]*(#.*)?$ ]] && continue
    [[ $line =~ ^(N8N_[A-Z0-9_]+)=(.*)$ ]] || fail 'Invalid env line; use N8N_NAME=value without shell expressions.'
    key=${BASH_REMATCH[1]}; value=${BASH_REMATCH[2]}
    for existing in "${keys[@]}"; do [[ $existing != "$key" ]] || fail "Duplicate setting: $key"; done
    if [[ $value == \"*\" || $value == \'*\' ]]; then value=${value:1:${#value}-2}; fi
    [[ $value != *'$'* && $value != *'`'* && $value != *'"'* && $value != *"'"* ]] || fail "Unsupported characters in $key"
    keys+=("$key"); values+=("$value")
done < "$env_file"
for ((i=0; i<${#keys[@]}; i++)); do
    key=${keys[$i]}; value=${values[$i]}
    if [[ $value == GENERATE_ON_FIRST_RUN ]]; then
        # Refuse key generation if data already exists; it cannot decrypt old credentials.
        if [[ $key == N8N_ENCRYPTION_KEY ]]; then
            for data_dir in "$root/.vlm_data" "$root/VLM_DATA"; do
                if [[ -d "$data_dir" && -n $(ls -A "$data_dir") ]]; then
                    fail 'Existing data found. Restore the original encryption key in .env.'
                fi
            done
        fi
        printf 'Goal: Generate an independent secret for %s.\nRUN: openssl rand -hex 32 (output hidden)\n' "$key"
        value=$(openssl rand -hex 32)
        [[ $value =~ ^[a-f0-9]{64}$ ]] || fail 'Secret generation failed.'
        values[$i]=$value
    fi
    # Explicit file values override inherited process variables for Compose.
    export "$key=$value"
done
for key in N8N_PROJECT_NAME N8N_HOST N8N_PORT N8N_VERSION N8N_DATA_PATH N8N_TIMEZONE N8N_OPEN_BROWSER N8N_DOCKER_CONTEXT N8N_DOCKER_TIMEOUT_SECONDS N8N_STARTUP_TIMEOUT_SECONDS N8N_ENCRYPTION_KEY; do
    found=false
    for existing in "${keys[@]}"; do [[ $existing != "$key" ]] || found=true; done
    [[ $found == true && -n ${!key} ]] || fail "Missing required setting: $key"
done
[[ $N8N_HOST == 127.0.0.1 ]] || fail 'N8N_HOST must be 127.0.0.1.'
[[ $N8N_DOCKER_CONTEXT == desktop-linux ]] || fail 'N8N_DOCKER_CONTEXT must be desktop-linux.'
[[ $N8N_PROJECT_NAME =~ ^[a-z0-9][a-z0-9_-]*$ ]] || fail 'Invalid project name.'
[[ $N8N_VERSION == latest || $N8N_VERSION =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail 'Use N8N_VERSION=latest or an exact version such as 2.47.7.'
[[ $N8N_DATA_PATH == ./.vlm_data || $N8N_DATA_PATH == ./VLM_DATA ]] || fail 'N8N_DATA_PATH must be ./.vlm_data or the legacy ./VLM_DATA.'
[[ ! -L "$root/${N8N_DATA_PATH#./}" ]] || fail 'Data directory must not be a symbolic link.'
[[ $N8N_OPEN_BROWSER == true || $N8N_OPEN_BROWSER == false ]] || fail 'N8N_OPEN_BROWSER must be true or false.'
for key in N8N_PORT N8N_DOCKER_TIMEOUT_SECONDS N8N_STARTUP_TIMEOUT_SECONDS; do
    value=${!key}
    [[ $value =~ ^[1-9][0-9]{0,4}$ ]] || fail "Invalid positive integer: $key"
    (( value <= 65535 )) || fail "Value too large: $key"
done
case $N8N_RUNNERS_MODE in
    internal) ;;
    external)
        [[ -n $N8N_RUNNERS_AUTH_TOKEN ]] || fail 'Missing required setting: N8N_RUNNERS_AUTH_TOKEN'
        [[ $N8N_ENCRYPTION_KEY != "$N8N_RUNNERS_AUTH_TOKEN" ]] || fail 'Encryption key and runner token must differ.' ;;
    *) fail 'N8N_RUNNERS_MODE must be internal or external.' ;;
esac

# Keep comments and all non-placeholder lines; secrets never enter command arguments.
temp_file=$(mktemp "$root/.n8n_env.XXXXXX")
while IFS= read -r line || [[ -n $line ]]; do
    line=${line%$'\r'}
    if [[ $line =~ ^(N8N_[A-Z0-9_]+)=(.*)$ ]]; then
        key=${BASH_REMATCH[1]}; raw=${BASH_REMATCH[2]}
        if [[ $raw == GENERATE_ON_FIRST_RUN || $raw == '"GENERATE_ON_FIRST_RUN"' || $raw == "'GENERATE_ON_FIRST_RUN'" ]]; then line="$key=${!key}"; fi
    fi
    printf '%s\n' "$line"
done < "$env_file" > "$temp_file"
run 'Save local settings with owner-only permissions.' mv -- "$temp_file" "$env_file"
temp_file=''
if [[ $mode == check ]]; then printf 'Local macOS configuration checks passed. No containers started.\n'; exit; fi

if ! command -v docker >/dev/null; then
    printf 'Docker Desktop is missing. Install the Mac version for your processor from:\nhttps://docs.docker.com/desktop/setup/install/mac-install/\n'
    read -r -p 'Open the official installation page? [y/N] ' answer || answer=''
    if [[ $answer == y || $answer == Y ]]; then run 'Open Docker installation instructions.' open 'https://docs.docker.com/desktop/setup/install/mac-install/'; fi
    fail 'Install Docker Desktop, complete its onboarding, then run this launcher again.'
fi
run 'Start Docker Desktop; complete its agreement in the application.' open -a Docker
deadline=$((SECONDS + N8N_DOCKER_TIMEOUT_SECONDS))
while :; do
    printf 'Goal: Wait for the local Docker Desktop Linux engine.\nRUN: docker --context desktop-linux info (output hidden)\n'
    if docker --context desktop-linux info >/dev/null 2>&1; then break; fi
    (( SECONDS < deadline )) || fail 'Docker engine timeout. Complete Docker Desktop onboarding and rerun.'
    printf 'Waiting for Docker Desktop...\n'
    sleep 3
done
dc=(docker --context desktop-linux compose --project-directory "$root" --env-file "$env_file" -f "$compose_file" -p "$N8N_PROJECT_NAME")
run 'Check Docker Compose availability.' docker --context desktop-linux compose version

# Keep command descriptions visible when capturing Docker metadata.
docker_query() {
    local purpose=$1; shift
    { printf 'Goal: %s\nRUN: docker --context desktop-linux' "$purpose"; printf ' %q' "$@"; printf '\n'; } >&2
    docker --context desktop-linux "$@"
}

resolve_latest() {
    local arch rows platform version target='' repo platforms current answer
    local image=docker.n8n.io/n8nio/n8n
    local inspect=(buildx imagetools inspect)
    arch=$(docker_query 'Identify the Linux engine architecture.' info --format '{{.Architecture}}')
    case $arch in
        amd64|x86_64) arch=amd64 ;;
        arm64|aarch64) arch=arm64 ;;
        *) fail 'Unsupported Docker engine architecture.' ;;
    esac
    rows=$(docker_query 'Read the stable n8n version without pulling images.' "${inspect[@]}" "$image:latest" --format '{{range $p, $i := .Image}}{{println $p (index $i.Config.Labels `org.opencontainers.image.version`)}}{{end}}') || fail 'Cannot read n8n:latest. Check Docker Buildx and registry access.'
    while read -r platform version; do
        [[ $platform == "linux/$arch" ]] || continue
        [[ -z $target && $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail 'Expected a single stable n8n version.'
        target=$version
    done <<< "$rows"
    [[ -n $target ]] || fail "No stable n8n version for linux/$arch."
    local repos=("$image")
    local components=n8n
    if [[ $N8N_RUNNERS_MODE == external ]]; then
        repos+=(n8nio/runners)
        components='n8n and Runners'
    fi
    for repo in "${repos[@]}"; do
        platforms=$(docker_query "Verify $repo:$target for linux/$arch." "${inspect[@]}" "$repo:$target" --format '{{range .Manifest.Manifests}}{{println .Platform.OS .Platform.Architecture}}{{end}}') || fail "Could not verify $repo:$target. No update applied."
        [[ $'\n'$platforms$'\n' == *$'\n'"linux $arch"$'\n'* ]] || fail "$repo:$target is unavailable for linux/$arch."
    done

    current=$(docker_query 'Check the current n8n image including stopped containers in this project.' ps -a --filter "label=com.docker.compose.project=$N8N_PROJECT_NAME" --filter 'label=com.docker.compose.service=n8n_dcsvc' --format '{{.Image}}')
    if [[ -n $current ]]; then
        [[ $current =~ ^(docker\.n8n\.io/)?n8nio/n8n:([0-9]+\.[0-9]+\.[0-9]+)$ ]] || fail 'Cannot identify a unique current n8n version. Inspect the Compose project before updating.'
        current=${BASH_REMATCH[2]}
        local before after i
        IFS=. read -r -a before <<< "$current"
        IFS=. read -r -a after <<< "$target"
        for i in 0 1 2; do
            (( 10#${before[i]} <= 10#${after[i]} )) || fail "Refusing downgrade from $current to $target."
            if (( 10#${before[i]} < 10#${after[i]} )); then break; fi
        done
    fi
    if [[ $current == "$target" ]]; then
        printf 'n8n %s is already current. Starting the project.\n' "$target"
    else
        printf '%s: %s -> %s (stable, linux/%s).\n' "$components" "${current:-no container found}" "$target" "$arch"
        printf 'Back up .env and %s with n8n stopped. For 2.x to 3.x, check Settings > Migration Report first.\n' "$N8N_DATA_PATH"
        printf 'Deploy %s at %s now? [y/N] ' "$components" "$target"
        read -r answer || answer=''
        case $answer in
            [yY]|[yY][eE][sS]) ;;
            *) printf 'Deployment skipped. Containers unchanged.\n'; exit 0 ;;
        esac
    fi
    export N8N_VERSION="$target"
}

printf 'Runner mode: %s\n' "$N8N_RUNNERS_MODE"
if [[ $N8N_RUNNERS_MODE == internal ]]; then
    printf 'Internal mode has less isolation. Use trusted workflows only. The previous runner container will be removed after readiness.\n'
fi
if [[ $N8N_VERSION == latest ]]; then resolve_latest; fi
run 'Validate Compose without displaying secrets.' "${dc[@]}" config --quiet
run 'Create the persistent local data directory.' mkdir -p -- "$root/${N8N_DATA_PATH#./}"
if ! run 'Download images and start n8n in the selected runner mode.' "${dc[@]}" up -d --pull always; then
    run 'Show container state.' "${dc[@]}" ps || true
    fail 'Compose failed. Resolve the displayed error and rerun.'
fi
url="http://localhost:$N8N_PORT/"
deadline=$((SECONDS + N8N_STARTUP_TIMEOUT_SECONDS))
while :; do
    printf "Goal: Check n8n readiness.\nRUN: curl --noproxy '*' --fail --silent --show-error --max-time 5 http://127.0.0.1:%s/healthz/readiness\n" "$N8N_PORT"
    if curl --noproxy '*' --fail --silent --show-error --max-time 5 "http://127.0.0.1:$N8N_PORT/healthz/readiness" >/dev/null 2>&1; then break; fi
    (( SECONDS < deadline )) || { run 'Show container state.' "${dc[@]}" ps; fail 'n8n readiness timed out. Inspect Docker Desktop container logs.'; }
    printf 'Waiting for n8n...\n'
    sleep 3
done
if [[ $N8N_RUNNERS_MODE == internal ]]; then
    run 'Remove only the previous external runner of this project, if present.' "${dc[@]}" --profile runner-cleanup rm --stop --force runners_dcsvc
fi
printf 'Local n8n is ready. Open: %s\n' "$url"
if [[ $N8N_OPEN_BROWSER == true ]]; then run 'Open the ready n8n UI.' open "$url"; fi
