#!/bin/sh
set -eu
[ "$(id -u)" != 0 ] || { echo 'Run as your normal desktop user, without sudo.' >&2; exit 1; }
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
[ "${here##*/}" = groundsurf-slope-stability-portable ] && [ -f "$here/.groundsurf-portable" ] || { echo 'Run the installed uninstaller, not the extracted copy.' >&2; exit 1; }
data=${here%/*}
desktop="$data/applications/groundsurf-slope-stability-portable.desktop"
if [ -f "$desktop" ] && [ ! -L "$desktop" ] && grep -Fxq 'X-GroundSurf-Portable=true' "$desktop"; then rm -f -- "$desktop"; fi
rm -f -- "$data/icons/hicolor/scalable/apps/groundsurf-slope-stability-portable.svg"
for f in GroundSurf-Slope-S056.html Selborne-teaching-section.json GroundSurf-Selborne-Tutorial-Notes.md verification.md groundsurf.svg README.txt launch.sh uninstall.sh .groundsurf-portable; do
    rm -f -- "$here/$f"
done
if ! rmdir -- "$here" 2>/dev/null; then printf 'Preserved additional files in %s\n' "$here"; fi
echo 'GroundSurf portable installation removed.'
