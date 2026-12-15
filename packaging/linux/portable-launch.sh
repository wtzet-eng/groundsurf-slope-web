#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
app="$here/GroundSurf-Slope-S056.html"
if command -v xdg-open >/dev/null 2>&1; then
    exec xdg-open "$app"
fi
for browser in firefox firefox-esr chromium chromium-browser google-chrome microsoft-edge; do
    if command -v "$browser" >/dev/null 2>&1; then
        exec "$browser" "$app"
    fi
done
printf '%s\n' 'Open GroundSurf-Slope-S056.html in an installed graphical browser.' >&2
exit 1
