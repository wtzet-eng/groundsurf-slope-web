#!/bin/sh
set -eu
repo=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
runtime=${ELECTRON_DIST:?Set ELECTRON_DIST to verified Electron v45.7.0 Linux x64}
test "$(cat "$runtime/version")" = 45.7.0
test "$(uname -m)" = x86_64
out=${1:-"$repo/downloads/groundsurf-slope-desktop_0.5.6-1_amd64.deb"}
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
trap 'exit 1' HUP INT TERM
chmod 755 "$stage"
base="$stage/usr/lib/groundsurf-slope-desktop"
mkdir -p "$base/app" "$stage/DEBIAN" "$stage/usr/bin" "$stage/usr/share/applications" "$stage/usr/share/icons/hicolor/scalable/apps" "$stage/usr/share/doc/groundsurf-slope-desktop"
cp -a "$runtime/." "$base/"
for f in main.cjs package.json; do install -m 644 "$repo/packaging/desktop/$f" "$base/app/$f"; done
for f in GroundSurf-Slope-S056.html Selborne-teaching-section.json GroundSurf-Selborne-Tutorial-Notes.md verification.md; do
  install -m 644 "$repo/$f" "$base/app/$f"
done
install -m 644 "$repo/assets/groundsurf.svg" "$base/app/groundsurf.svg"
install -m 644 "$repo/assets/groundsurf.svg" "$stage/usr/share/icons/hicolor/scalable/apps/groundsurf-slope-desktop.svg"
install -m 644 "$repo/packaging/desktop/README.txt" "$stage/usr/share/doc/groundsurf-slope-desktop/README"
cat > "$stage/usr/bin/groundsurf-slope-desktop" <<'LAUNCH'
#!/bin/sh
set -eu
BASE=/usr/lib/groundsurf-slope-desktop
# Never bypass the renderer sandbox.
exec "$BASE/electron" "$BASE/app"
LAUNCH
chmod 755 "$stage/usr/bin/groundsurf-slope-desktop"
cat > "$stage/usr/share/applications/groundsurf-slope-desktop.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=GroundSurf Slope Stability (Desktop)
Comment=Offline slope stability research workspace
Exec=groundsurf-slope-desktop
Icon=groundsurf-slope-desktop
Terminal=false
Categories=Science;Geoscience;
StartupNotify=true
DESKTOP
# The package owns the standard Chromium sandbox helper as root.
chmod -R go-w "$base"
chmod 4755 "$base/chrome-sandbox"
size=$(du -sk "$stage/usr" | cut -f1)
cat > "$stage/DEBIAN/control" <<EOF
Package: groundsurf-slope-desktop
Version: 0.5.6-1
Architecture: amd64
Maintainer: GroundSurf <317638002+wtzet-eng@users.noreply.github.com>
Section: science
Priority: optional
Installed-Size: $size
Depends: libc6, libgtk-3-0t64 | libgtk-3-0, libnss3, libnspr4, libgbm1, libasound2t64 | libasound2, libatk1.0-0t64 | libatk1.0-0, libatk-bridge2.0-0t64 | libatk-bridge2.0-0, libcups2t64 | libcups2, libdrm2, libxkbcommon0, libx11-6, libxcomposite1, libxdamage1, libxfixes3, libxrandr2, libdbus-1-3, libglib2.0-0t64 | libglib2.0-0, libpango-1.0-0, libcairo2, libxcb1, libxext6, libxshmfence1
Homepage: https://groundsurf.net/slope/
Description: GroundSurf Slope Stability standalone desktop evaluation
 Independent offline scientific workspace with bundled sandboxed Electron.
 Includes Selborne teaching data. No external browser needed.
 Educational research preview, not qualified engineering design software.
EOF
desktop-file-validate "$stage/usr/share/applications/groundsurf-slope-desktop.desktop"
(cd "$stage" && find usr -type f -print | LC_ALL=C sort | xargs md5sum > DEBIAN/md5sums)
mkdir -p "$(dirname "$out")"
dpkg-deb --root-owner-group -Zxz -z3 --build "$stage" "$out"
