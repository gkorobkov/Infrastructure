#!/bin/bash
set -e
cd "$(dirname "$0")"
if ! python3 -c 'from http.server import ThreadingHTTPServer' 2>/dev/null; then
    for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        if [ -x "$brew" ]; then
            echo "Для запуска нужен Python 3. Установка через Homebrew."
            "$brew" install python
            export PATH="$(dirname "$brew"):$PATH"
            break
        fi
    done
fi
if ! python3 -c 'from http.server import ThreadingHTTPServer' 2>/dev/null; then
    echo "Установите Python 3 с https://www.python.org/downloads/macos/ и повторите запуск."
    exit 1
fi
exec python3 profile-server.py
