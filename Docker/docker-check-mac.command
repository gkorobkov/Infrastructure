#!/bin/sh
# macOS: diagnostics only, except for downloading/running hello-world.
export PATH="/Applications/Docker.app/Contents/Resources/bin:$HOME/Applications/Docker.app/Contents/Resources/bin:$HOME/.docker/bin:$PATH"
umask 077
[ -n "$TMPDIR" ] || TMPDIR=/tmp
script_dir=$(CDPATH= cd -P "$(dirname "$0")" && pwd -P) || { printf '%s\n' 'FAIL: Не удалось определить папку скрипта.' >&2; exit 1; }
report_name="report_$(date '+%Y-%m-%d_%H-%M-%S')_mac_$.log"
work=$(mktemp -d "$TMPDIR/docker-check-mac.XXXXXX") || { printf '%s\n' 'FAIL: Не удалось создать временную папку диагностики.' >&2; exit 1; }
trap 'rm -f "$work/out" "$work/timed"; rmdir "$work" 2>/dev/null || :' 0
report="$script_dir/$report_name"
if ! (set -C; : >"$report") 2>/dev/null; then
  printf '%s\n' 'WARN: Не удалось создать отчет рядом со скриптом. Используется временная папка macOS.'
  report="$work/$report_name"
  if ! (set -C; : >"$report") 2>/dev/null; then
    printf '%s\n' 'FAIL: Не удалось создать файл отчета. Проверьте права на запись и свободное место.' >&2
    exit 1
  fi
fi
printf '%s\n' "Отчет диагностики: $report" 'Отчет уже создан и пополняется во время проверки.' 'Если проверка зависла, откройте этот файл и отправьте преподавателю после проверки на чувствительные данные.' ''
detail() { printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >>"$report"; }
say() { printf '%s\n' "$*"; detail "$*"; }
detail "Report: $report"
detail 'START: System and virtualization'
row() { say "$(printf '[%-4s] %-22s %s' "$1" "$2" "$3")"; }
brief() { printf '%s\n' "$last" | awk 'NF { print substr($0,1,150); exit }'; }
failure() {
  case "$last" in
    *"timed out"*|*"timeout"*|*"deadline exceeded"*) printf '%s' 'Timeout; check network or Engine.' ;;
    *"no such host"*|*"Could not resolve"*) printf '%s' 'DNS resolution failed.' ;;
    *"x509"*|*"certificate"*|*"TLS handshake"*) printf '%s' 'TLS/certificate error; check clock and proxy.' ;;
    *"429"*|*"toomanyrequests"*) printf '%s' 'Registry rate limit; sign in or retry later.' ;;
    *"no space left"*) printf '%s' 'Insufficient disk space.' ;;
    *) printf '%s' "$1" ;;
  esac
}
run() {
  title=$1; limit=$2; shift 2
  detail "START: $title (timeout ${limit}s)"
  rm -f "$work/timed"
  "$@" >"$work/out" 2>&1 & child=$!
  ( sleep "$limit"; if kill -0 "$child" 2>/dev/null; then
      : >"$work/timed"; kill -TERM "$child" 2>/dev/null || :
    fi ) & watchdog=$!
  wait "$child"; rc=$?
  kill "$watchdog" 2>/dev/null || :
  wait "$watchdog" 2>/dev/null || :
  last=$(cat "$work/out")
  cat "$work/out" >>"$report"
  if [ -f "$work/timed" ]; then last="Command timed out after $limit seconds"; detail "$last"; return 1; fi
  detail "Exit code: $rc"
  return "$rc"
}
cli=FAIL; compose=SKIP; local=SKIP; engine=SKIP; pull=SKIP; execution=SKIP
say "=== Docker Desktop diagnostics (macOS) ==="
say "System and virtualization"
if run "macOS version" 10 sw_vers; then row INFO macOS "$(printf '%s\n' "$last" | awk '/ProductVersion:/ {print $2}')"; else row WARN macOS 'Version unavailable'; fi
if run "CPU architecture" 10 uname -m; then row INFO CPU "$last"; fi
if run "Hypervisor support" 10 sysctl -n kern.hv_support; then
  case "$last" in 1) row PASS Virtualization 'Hypervisor supported';; 0) row WARN Virtualization 'Not supported in this environment; see README 5.4';; *) row WARN Virtualization 'Not confirmed';; esac
else row WARN Virtualization 'Not confirmed; see report'; fi
if run "Memory" 10 sysctl -n hw.memsize; then row INFO RAM "$(printf '%s\n' "$last" | awk '{printf "%.1f GiB",$1/1073741824}')"; fi
if run "Free disk space" 10 df -h "$HOME"; then row INFO 'Home disk' "$(printf '%s\n' "$last" | awk 'END {print $4 " free"}')"; fi
if [ -d /Applications/Docker.app ] || [ -d "$HOME/Applications/Docker.app" ]; then row PASS 'Docker Desktop' 'Application found'; else row WARN 'Docker Desktop' 'Application not found in usual directories'; fi
if pgrep -x com.docker.backend >/dev/null 2>&1; then detail 'Docker backend detected'; else detail 'Docker backend process not detected'; fi
say ""; say "Docker and container checks"
if run "Registry HTTPS from host" 20 curl --connect-timeout 8 --max-time 15 -sS -o /dev/null -w 'HTTP %{http_code}\n' https://registry-1.docker.io/v2/ && [ "$last" = 'HTTP 401' ]; then row PASS 'Registry HTTPS (host)' 'HTTP 401 (expected)'; else row WARN 'Registry HTTPS (host)' "$(failure 'Unexpected response; see report')"; fi
if command -v docker >/dev/null 2>&1; then
  if run "Docker CLI version" 30 docker --version; then cli=PASS; row PASS 'Docker CLI' "$(brief)"; else row FAIL 'Docker CLI' 'Version check failed; see report'; fi
  compose=FAIL
  if run "Docker Compose version" 30 docker compose version; then compose=PASS; row PASS Compose "$(brief)"; else row FAIL Compose 'Update Docker Desktop'; fi
  local=FAIL
  if [ -n "$DOCKER_HOST" ]; then
    detail "DOCKER_HOST set; Engine skipped."
  elif run "Active Docker context" 30 docker context show; then
    context=$last
    case "$context" in
      ""|*[!A-Za-z0-9_.-]*|-*) detail "Unexpected context name." ;;
      *) if run "Context endpoint" 30 docker context inspect "$context" --format '{{.Endpoints.docker.Host}}'; then
        case "$last" in
          unix:///var/run/docker.sock|"unix://$HOME/.docker/run/docker.sock") local=PASS ;;
        esac
      fi ;;
    esac
  fi
  if [ "$local" = PASS ]; then
    row PASS 'Local context' "$context"
    engine=FAIL
    say "[WAIT] Checking Docker Engine (up to 30 seconds)..."
    if run "Engine OS" 30 docker --context "$context" info --format '{{.OSType}}' && [ "$last" = linux ]; then
      engine=PASS
      row PASS 'Linux Engine' 'Running (Linux)'
      run "Engine resources" 30 docker --context "$context" info --format 'Server={{.ServerVersion}} OS={{.OSType}} Arch={{.Architecture}} CPUs={{.NCPU}} MemoryBytes={{.MemTotal}} Containers={{.Containers}} Running={{.ContainersRunning}} Images={{.Images}}' || :
      run "Docker storage usage" 30 docker --context "$context" system df || :
      pull=FAIL
      say "Checking hello-world (Docker Hub and container runtime)..."
      if run "Download official hello-world image" 180 docker --context "$context" pull hello-world; then pull=PASS; row PASS 'Image download' 'hello-world available from Docker Hub'; else row FAIL 'Image download' "$(failure 'Download failed; see README 5.5 and report')"; fi
      if [ "$pull" = PASS ] || run "Check cached hello-world image" 30 docker --context "$context" image inspect --format '{{.Id}}' hello-world; then
        execution=FAIL
        if run "Create and execute hello-world container" 60 docker --context "$context" run --rm --pull=never hello-world; then
          case "$last" in *"Hello from Docker!"*) execution=PASS ;; esac
        fi
      fi
      case "$execution" in
        PASS) row PASS 'Container execution' 'Hello from Docker! (exit 0)' ;;
        FAIL) row FAIL 'Container execution' "$(failure 'Container test failed; see README 5.6 and report')" ;;
        *) row SKIP 'Container execution' 'hello-world image unavailable' ;;
      esac
    else
      row FAIL 'Linux Engine' 'Unavailable or not in Linux mode; see README 5.4'
      row SKIP 'Image download' 'Linux Engine unavailable'
      row SKIP 'Container execution' 'Linux Engine unavailable'
    fi
  else
    row FAIL 'Local context' 'Not verified; check DOCKER_HOST/context (README 5.2)'
    row SKIP 'Linux Engine' 'Local context not verified'
    row SKIP 'Image download' 'Local context not verified'
    row SKIP 'Container execution' 'Local context not verified'
  fi
else
  row FAIL 'Docker CLI' 'Not found; install Docker Desktop or check CLI settings'
  for stage in Compose 'Local context' 'Linux Engine' 'Image download' 'Container execution'; do row SKIP "$stage" 'Docker CLI unavailable'; done
fi
say ""
passed=0
for status in "$cli" "$compose" "$local" "$engine" "$pull" "$execution"; do [ "$status" != PASS ] || passed=$((passed+1)); done
rc=1
if [ "$cli/$compose/$local/$engine/$pull/$execution" = PASS/PASS/PASS/PASS/PASS/PASS ]; then
  row PASS RESULT "Docker is ready. ($passed/6 core checks passed)"; rc=0
else row FAIL RESULT "$passed/6 core checks passed. Follow failed steps; README section 5."; fi
if [ "$rc" -ne 0 ]; then
  say ""; say "=== ЧТО ДЕЛАТЬ ДАЛЬШЕ ==="
  if [ "$cli" != PASS ] || [ "$compose" != PASS ]; then
    say "1. Установите или обновите Docker Desktop для своего процессора (Apple Silicon / Intel)."
    say "   https://docs.docker.com/desktop/setup/install/mac-install/"
    say "2. Запустите Docker Desktop из Программы, завершите первоначальную настройку."
    say "3. Откройте новый Terminal и повторите docker-check-mac.command."
    say "https://github.com/gkorobkov/Infrastructure/blob/main/Docker/README_Docker_Setup_ru.md#21-macos"
  elif [ "$local" != PASS ]; then
    say "1. Откройте Docker Desktop. В Terminal проверьте docker context ls."
    say "2. Если desktop-linux есть в списке и нужен локальный Docker, выполните:"
    say "   unset DOCKER_HOST DOCKER_CONTEXT"
    say "   docker context use desktop-linux"
    say "3. В этом же Terminal повторите проверку. Не переключайте намеренно удаленный контекст."
    say "https://github.com/gkorobkov/Infrastructure/blob/main/Docker/README_Docker_Setup_ru.md#52-проверка-docker-cli-и-engine"
  elif [ "$engine" != PASS ]; then
    say "1. Проверьте версию macOS и процессор: меню Apple > Об этом Mac."
    say "2. Проверьте требования Docker Desktop. В виртуальной машине нужна поддержка вложенной виртуализации."
    say "3. Сохраните работу, завершите Docker Desktop через Quit, затем снова запустите из Программы."
    say "4. Дождитесь запуска Engine и повторите проверку. Не используйте сброс данных."
    say "https://github.com/gkorobkov/Infrastructure/blob/main/Docker/README_Docker_Setup_ru.md#54-macos--диагностика-запуска-docker"
  else
    if [ "$pull" != PASS ]; then
      say "1. Проверьте интернет, DNS и прокси Docker Desktop. В Terminal:"
      say "   nslookup registry-1.docker.io"
      say "   curl -I https://registry-1.docker.io/v2/"
      say "   docker pull hello-world"
      say "HTTP 401 от реестра без токена — нормальный ответ. При 429 войдите в Docker Hub или повторите позже."
      say "При TLS-ошибке проверьте дату и сертификаты; не отключайте TLS."
      say "https://github.com/gkorobkov/Infrastructure/blob/main/Docker/README_Docker_Setup_ru.md#55-не-скачиваются-образы"
    fi
    if [ "$execution" = FAIL ]; then
      say "2. Проверьте свободное место, сохраните работу и перезапустите Docker Desktop через Troubleshoot > Restart."
      say "   docker run --rm --pull=never hello-world"
      say "Не удаляйте контейнеры, тома или пользовательские данные для исправления ошибки."
      say "https://github.com/gkorobkov/Infrastructure/blob/main/Docker/README_Docker_Setup_ru.md#56-не-запускаются-контейнеры"
    fi
    say "После исправления повторите docker-check-mac.command."
  fi
else
  say "Docker готов. Можно переходить к установке n8n или Qdrant."
fi
detail "END: diagnostic exit code $rc"
say "Отчет диагностики: $report"
say "Если исправление не помогло, отправьте преподавателю отчет после проверки на чувствительные данные."
if [ -t 0 ]; then printf 'Press Enter to close: '; read -r answer || :; fi
exit "$rc"
