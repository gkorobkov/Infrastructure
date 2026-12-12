#!/bin/sh
# macOS: diagnostics only, except for downloading/running hello-world.
export PATH="/Applications/Docker.app/Contents/Resources/bin:$HOME/Applications/Docker.app/Contents/Resources/bin:$HOME/.docker/bin:$PATH"
umask 077
[ -n "$TMPDIR" ] || TMPDIR=/tmp
work=$(mktemp -d "$TMPDIR/docker-check-mac.XXXXXX") || exit 1
report="$work/docker-check.log"
trap 'rm -f "$work/out" "$work/timed"' 0
say() { printf '%s\n' "$*" | tee -a "$report"; }
run() {
  title=$1; limit=$2; shift 2
  say ""; say "--- $title ---"
  rm -f "$work/timed"
  "$@" >"$work/out" 2>&1 & child=$!
  ( sleep "$limit"; if kill -0 "$child" 2>/dev/null; then
      : >"$work/timed"; kill -TERM "$child" 2>/dev/null || :
    fi ) & watchdog=$!
  wait "$child"; rc=$?
  kill "$watchdog" 2>/dev/null || :
  wait "$watchdog" 2>/dev/null || :
  last=$(cat "$work/out")
  cat "$work/out" | tee -a "$report"
  if [ -f "$work/timed" ]; then say "FAIL: timed out after $limit seconds"; return 1; fi
  say "Exit code: $rc"
  return "$rc"
}
cli=FAIL; compose=SKIP; local=SKIP; engine=SKIP; pull=SKIP; execution=SKIP
say "=== Docker Desktop diagnostics (macOS) ==="
say "No automatic repairs, restarts or data cleanup. Review report before sharing."
run "macOS version" 10 sw_vers || :
run "CPU architecture" 10 uname -m || :
run "Hypervisor support (0 means unsupported when available)" 10 sysctl kern.hv_support || :
run "Memory" 10 sysctl hw.memsize || :
run "Free disk space" 10 df -h / "$HOME" || :
if [ -d /Applications/Docker.app ] || [ -d "$HOME/Applications/Docker.app" ]; then
  say "Docker Desktop application found."
else say "WARN: Docker.app not found in usual installation directories."; fi
if pgrep -x com.docker.backend >/dev/null 2>&1; then say "Docker backend process detected."; else say "WARN: Docker backend process not detected. Start Docker Desktop manually."; fi
run "Registry HTTPS from host (401 expected)" 20 curl --connect-timeout 8 --max-time 15 -sS -o /dev/null -w 'HTTP %{http_code}\n' https://registry-1.docker.io/v2/ || :
say "Host connectivity is informational; Engine networking may differ."
if command -v docker >/dev/null 2>&1; then
  if run "Docker CLI version" 30 docker --version; then cli=PASS; fi
  compose=FAIL
  if run "Docker Compose version" 30 docker compose version; then compose=PASS; fi
  local=FAIL
  if [ -n "$DOCKER_HOST" ]; then
    say "WARN: DOCKER_HOST is set. Skipping Engine and smoke test to avoid unintended endpoints."
  elif run "Active Docker context" 30 docker context show; then
    context=$last
    case "$context" in
      ""|*[!A-Za-z0-9_.-]*|-*) say "Unexpected context name." ;;
      *) if run "Context endpoint" 30 docker context inspect "$context" --format '{{.Endpoints.docker.Host}}'; then
        case "$last" in
          unix:///var/run/docker.sock|"unix://$HOME/.docker/run/docker.sock") local=PASS ;;
        esac
      fi ;;
    esac
  fi
  if [ "$local" = PASS ]; then
    engine=FAIL
    if run "Engine OS" 30 docker --context "$context" info --format '{{.OSType}}' && [ "$last" = linux ]; then
      engine=PASS
      run "Engine resources" 30 docker --context "$context" info --format 'Server={{.ServerVersion}} OS={{.OSType}} Arch={{.Architecture}} CPUs={{.NCPU}} MemoryBytes={{.MemTotal}} Containers={{.Containers}} Running={{.ContainersRunning}} Images={{.Images}}' || :
      run "Docker storage usage" 30 docker --context "$context" system df || :
      pull=FAIL
      if run "Download official hello-world image" 180 docker --context "$context" pull hello-world; then pull=PASS; fi
      if [ "$pull" = PASS ] || run "Check cached hello-world image" 30 docker --context "$context" image inspect --format '{{.Id}}' hello-world; then
        execution=FAIL
        if run "Create and execute hello-world container" 60 docker --context "$context" run --rm --pull=never hello-world; then
          case "$last" in *"Hello from Docker!"*) execution=PASS ;; esac
        fi
      fi
      [ "$pull" = PASS ] || say "Image download failed; see README section 4.5."
      [ "$execution" = PASS ] || say "Container test incomplete or failed; see README section 4.6."
    else say "Start Docker Desktop; see README section 4.4."; fi
  else say "Select a local Docker Desktop context manually; see README section 4.2."; fi
else say "Docker CLI not found; install Docker Desktop or check CLI settings."; fi
say ""; say "=== RESULT ==="
say "Docker CLI              $cli"
say "Compose                 $compose"
say "Local context           $local"
say "Linux Engine            $engine"
say "Image download          $pull"
say "Container execution     $execution"
rc=1
if [ "$cli/$compose/$local/$engine/$pull/$execution" = PASS/PASS/PASS/PASS/PASS/PASS ]; then
  say "Docker is ready."; rc=0
else say "Docker check incomplete or failed. See Docker/README_Docker_Setup_ru.md - Troubleshooting."; fi
say "Report: $report"
if [ -t 0 ]; then printf 'Press Enter to close: '; read -r answer || :; fi
exit "$rc"
