#!/bin/sh
set -eu
if [ "$(uname -s)" != "Linux" ]; then
    echo "Use build-linux.sh on Linux" >&2
    exit 1
fi
root=$(CDPATH='' cd "$(dirname "$0")" && pwd)
sh "$root/build.sh"
if [ "$#" -gt 0 ]; then
    exec "$root/build/ftftlc" "$@"
fi
