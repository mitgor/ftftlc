#!/bin/sh
set -eu
if [ "$(uname -s)" != "Darwin" ]; then
    echo "Use build-macos.sh on macOS" >&2
    exit 1
fi
root=$(CDPATH='' cd "$(dirname "$0")" && pwd)
sh "$root/build.sh"
if [ "$#" -gt 0 ]; then
    exec "$root/build/ftftlc" "$@"
fi
