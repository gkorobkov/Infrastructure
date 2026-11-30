#!/bin/sh
# Start proxy from Finder and explicitly approve an optional origin.
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
printf 'Trusted browser origin (https://example.com), or Enter for loopback only: '
IFS= read -r origin || exit 1
if [ -n "$origin" ]; then exec sh ./proxy-start-mac.command --allow-origin "$origin"; fi
exec sh ./proxy-start-mac.command
