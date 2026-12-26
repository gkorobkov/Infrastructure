#!/bin/sh
# Legacy entry point. All browser origins are accepted; no prompt is needed.
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
if [ ! -f ./proxy-start-mac.command ] || [ ! -f ./proxy-start-unix.sh ] || [ ! -f ./src/proxy-cli.js ]; then
  printf '%s\n' '[ERROR] Download the complete Infrastructure repository.' >&2
  exit 1
fi
exec /bin/sh ./proxy-start-mac.command "$@"
