#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ "$(id -u)" = 0 ] || [ "$(uname -s)" != Linux ] || [ "$(uname -m)" != x86_64 ]; then
 echo 'Requires ordinary user on Linux x86-64.' >&2; exit 1
fi
if ! command -v unshare >/dev/null 2>&1 || ! unshare -Ur true 2>/dev/null; then
 echo 'User namespaces unavailable. Use the supported installed package. No security setting was changed.' >&2; exit 1
fi
exec "$here/runtime/electron" "$here/runtime/app" "$@"
