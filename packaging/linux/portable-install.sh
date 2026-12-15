#!/bin/sh
set -eu
umask 022
[ "$(id -u)" != 0 ] || { echo 'Run as your normal desktop user, without sudo.' >&2; exit 1; }
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
data=${XDG_DATA_HOME:-"$HOME/.local/share"}
case "$data" in /*) ;; *) echo 'XDG_DATA_HOME must be absolute.' >&2; exit 1;; esac
# Reject paths requiring complex desktop-entry escaping; spaces are supported.
case "$data" in *\"*|*\\*|*\$*|*\`*|*%*) echo 'Unsupported character in data directory path.' >&2; exit 1;; esac
if printf '%s' "$data" | LC_ALL=C grep -q '[[:cntrl:]]'; then echo 'Control character in data directory path.' >&2; exit 1; fi
app="$data/groundsurf-slope-stability-portable"
desktop="$data/applications/groundsurf-slope-stability-portable.desktop"
icon="$data/icons/hicolor/scalable/apps/groundsurf-slope-stability-portable.svg"
marker="$app/.groundsurf-portable"
if [ -L "$app" ] || { [ -e "$app" ] && [ ! -f "$marker" ]; }; then
    echo "Refusing to overwrite an unrelated directory: $app" >&2; exit 1
fi
if [ -L "$desktop" ] || { [ -e "$desktop" ] && ! grep -Fxq 'X-GroundSurf-Portable=true' "$desktop"; }; then
    echo "Refusing to overwrite an unrelated desktop entry: $desktop" >&2; exit 1
fi
if [ -L "$icon" ] || { [ -e "$icon" ] && [ ! -f "$marker" ]; }; then
    echo "Refusing to overwrite an unrelated icon: $icon" >&2; exit 1
fi
for f in GroundSurf-Slope-S056.html Selborne-teaching-section.json GroundSurf-Selborne-Tutorial-Notes.md verification.md groundsurf.svg README.txt launch.sh uninstall.sh; do
    [ -f "$here/$f" ] || { echo "Missing payload: $f" >&2; exit 1; }
    [ ! -L "$app/$f" ] || { echo "Refusing symlink: $app/$f" >&2; exit 1; }
done
mkdir -p "$app" "$(dirname "$desktop")" "$(dirname "$icon")"
printf '%s\n' 'GroundSurf Slope Stability portable installation' > "$marker"
for f in GroundSurf-Slope-S056.html Selborne-teaching-section.json GroundSurf-Selborne-Tutorial-Notes.md verification.md groundsurf.svg README.txt; do
    install -m 644 "$here/$f" "$app/$f"
done
for f in launch.sh uninstall.sh; do install -m 755 "$here/$f" "$app/$f"; done
install -m 644 "$here/groundsurf.svg" "$icon"
cat > "$desktop" <<EOF
[Desktop Entry]
Type=Application
Name=GroundSurf Slope Stability (Portable)
Comment=Explore slope mechanics and geological uncertainty offline
Exec="$app/launch.sh"
Icon=groundsurf-slope-stability-portable
Terminal=false
Categories=Science;Geoscience;
StartupNotify=false
X-GroundSurf-Portable=true
EOF
chmod 644 "$desktop"
printf 'Installed in: %s\nLaunch from the application menu or run:\n  "%s/launch.sh"\nUninstall with:\n  "%s/uninstall.sh"\n' "$app" "$app" "$app"
