#!/bin/bash
# Verify macOS launcher configuration and deployment with isolated command mocks.
# Usage/example (from repository root): bash n8n/n8n-test-macos.sh
set -eo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/project with spaces" "$work/bin"
cp "$root/n8n-docker-compose-deploy-mac.sh" "$root/.env.example" "$root/n8n-compose-local.yaml" "$root"/n8n-runners-*.yaml "$work/project with spaces/"
project="$work/project with spaces"
# Keep the mocks first even when Docker Desktop is installed on the test Mac.
sed '/^export PATH=/d' "$root/n8n-docker-compose-deploy-mac.sh" > "$project/n8n-docker-compose-deploy-mac.sh"
cat > "$work/bin/uname" <<'EOF'
#!/bin/bash
echo Darwin
EOF
cat > "$work/bin/docker" <<'EOF'
#!/bin/bash
printf '%s %s\n' "$N8N_VERSION" "$*" >> "$N8N_TEST_TRACE"
case "$3" in
    info) echo x86_64 ;;
    ps) echo "docker.n8n.io/n8nio/n8n:${MOCK_CURRENT:-2.47.7}" ;;
    buildx)
        case "$6" in
            docker.n8n.io/n8nio/n8n:latest) printf 'linux/arm64 1.0.0\nlinux/amd64 %s\n' "${MOCK_STABLE:-3.5.6}" ;;
            docker.n8n.io/n8nio/n8n:3.5.6) echo 'linux amd64' ;;
            n8nio/runners:3.5.6) echo "${MOCK_RUNNER:-linux amd64}" ;;
            *) exit 2 ;;
        esac ;;
esac
exit 0
EOF
cat > "$work/bin/open" <<'EOF'
#!/bin/bash
exit 0
EOF
cp "$work/bin/open" "$work/bin/curl"
chmod +x "$work/bin/"*
export PATH="$work/bin:$PATH"
export N8N_TEST_TRACE="$work/trace"
launch() { bash "$project/n8n-docker-compose-deploy-mac.sh" "$@"; }
reject() {
    if launch check > "$work/rejected.log" 2>&1; then echo 'Expected rejection' >&2; exit 1; fi
    [[ ! -d "$project/.n8n_macos_lock" ]]
}
launch check
grep -qx "N8N_DATA_PATH=./.vlm_data" "$project/.env"
cp "$project/.env" "$work/original"
key=$(sed -n 's/^N8N_ENCRYPTION_KEY=//p' "$work/original")
token=$(sed -n 's/^N8N_RUNNERS_AUTH_TOKEN=//p' "$work/original")
[[ $key =~ ^[a-f0-9]{64}$ && $token =~ ^[a-f0-9]{64}$ && $key != "$token" ]]
launch check
cmp "$project/.env" "$work/original"
launch > "$work/deploy.log"
grep -q 'up -d --pull always' "$N8N_TEST_TRACE"
grep -q 'Local n8n is ready' "$work/deploy.log"
! grep -q "$key" "$work/deploy.log"
launch status
if grep -q 'imagetools' "$N8N_TEST_TRACE"; then exit 1; fi
sed 's/^N8N_VERSION=.*/N8N_VERSION=latest/' "$work/original" > "$project/.env"
cp "$project/.env" "$work/latest"
: > "$N8N_TEST_TRACE"
launch check > "$work/check.log"
[[ ! -s $N8N_TEST_TRACE ]]
launch <<< '' > "$work/decline.log" 2>&1
grep -q 'Deployment skipped' "$work/decline.log"
grep -q 'n8nio/runners:3.5.6' "$N8N_TEST_TRACE"
if MOCK_RUNNER='linux arm64' launch <<< y > "$work/runner.log" 2>&1; then exit 1; fi
grep -q 'unavailable for linux/amd64' "$work/runner.log"
if MOCK_STABLE='3.6.0-beta' launch <<< y > "$work/beta.log" 2>&1; then exit 1; fi
grep -q 'single stable' "$work/beta.log"
if MOCK_CURRENT=3.10.0 launch <<< y > "$work/older.log" 2>&1; then exit 1; fi
grep -q 'Refusing downgrade' "$work/older.log"
if grep -q ' up -d' "$N8N_TEST_TRACE"; then exit 1; fi
launch <<< yes > "$work/accept.log" 2>&1
grep -q '2.47.7 -> 3.5.6' "$work/accept.log"
grep -q '^3\.5\.6 .* up -d' "$N8N_TEST_TRACE"
MOCK_CURRENT=3.5.6 launch </dev/null > "$work/current.log" 2>&1
grep -q 'already current' "$work/current.log"
grep -q 'Local n8n is ready' "$work/current.log"
cmp "$project/.env" "$work/latest"
if grep -q 'runner-cleanup' "$N8N_TEST_TRACE"; then exit 1; fi
sed '/^N8N_RUNNERS_MODE=/d' "$work/original" > "$project/.env"
N8N_RUNNERS_MODE=internal launch > "$work/legacy.log"
grep -q 'Runner mode: external' "$work/legacy.log"
sed -e 's/^N8N_RUNNERS_MODE=.*/N8N_RUNNERS_MODE=internal/' -e '/^N8N_RUNNERS_AUTH_TOKEN=/d' "$work/latest" > "$project/.env"
: > "$N8N_TEST_TRACE"
launch <<< n > "$work/internal-decline.log" 2>&1
if grep -Eq 'runner-cleanup| up -d|n8nio/runners:' "$N8N_TEST_TRACE"; then exit 1; fi
MOCK_RUNNER='linux arm64' launch <<< y > "$work/internal.log" 2>&1
grep -q 'Runner mode: internal' "$work/internal.log"
grep -q 'Deploy n8n at 3.5.6' "$work/internal.log"
grep -q '^3\.5\.6 .* up -d' "$N8N_TEST_TRACE"
grep -q -- '--profile runner-cleanup rm --stop --force runners_dcsvc$' "$N8N_TEST_TRACE"
if grep -q 'n8nio/runners:' "$N8N_TEST_TRACE"; then exit 1; fi
for setting in 'N8N_RUNNERS_MODE=invalid' 'N8N_HOST=0.0.0.0' 'N8N_DOCKER_CONTEXT=remote' 'N8N_DATA_PATH=../outside' 'N8N_VERSION=next' 'N8N_PORT=0'; do
    name=${setting%%=*}
    sed "s|^$name=.*|$setting|" "$work/original" > "$project/.env"
    reject
done
cp "$work/original" "$project/.env"
printf '\nN8N_PORT=5679\n' >> "$project/.env"
reject
cp "$work/original" "$project/.env"
printf '\nN8N_TEST=$(touch SHOULD_NOT_EXIST)\n' >> "$project/.env"
reject
[[ ! -e "$project/SHOULD_NOT_EXIST" ]]
cp "$root/.env.example" "$project/.env"
mkdir -p "$project/.vlm_data"
touch "$project/.vlm_data/config"
reject
cp "$work/original" "$project/.env"
launch check
cmp "$project/.env" "$work/original"
mv "$project/.env" "$project/.env.local"
launch check
cmp "$project/.env" "$work/original"
printf 'macOS launcher checks passed; no software installed or containers started.\n'
