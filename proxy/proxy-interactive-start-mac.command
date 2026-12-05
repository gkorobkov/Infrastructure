#!/bin/sh
# Interactive macOS launcher, usable from Finder or Terminal.
# From the repository root: /bin/sh proxy/proxy-interactive-start-mac.command
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
if [ ! -f ./proxy-start-mac.command ] || [ ! -f ./proxy-start-unix.sh ] || [ ! -f ./src/proxy-cli.js ]; then
  printf '%s\n' '[ERROR] Download the complete Infrastructure repository.' >&2
  if [ -t 0 ]; then printf 'Press Enter to close. '; read -r answer || true; fi
  exit 1
fi
printf '%s\n' 'Universal HTTP Proxy — macOS'
printf '%s\n' 'Approve only a browser origin you trust. Leave empty for loopback only.'
printf 'Trusted browser origin (https://example.com): '
IFS= read -r origin || { printf '\n[ERROR] No input; proxy was not started.\n' >&2; exit 1; }
if [ -n "$origin" ]; then exec /bin/sh ./proxy-start-mac.command --allow-origin "$origin"; fi
exec /bin/sh ./proxy-start-mac.command
