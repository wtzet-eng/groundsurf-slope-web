#!/bin/sh
set -eu
repo=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
version=0.5.6-1
output="${1:-$repo/downloads/groundsurf-slope-stability_${version}_all.deb}"
case "$output" in /*) ;; *) output="$(pwd)/$output";; esac
stage=$(mktemp -d)
chmod 755 "$stage"
trap 'rm -rf "$stage"' EXIT HUP INT TERM
install -d "$stage/DEBIAN" "$stage/usr/share/groundsurf-slope-stability" "$stage/usr/share/applications" "$stage/usr/share/icons/hicolor/scalable/apps" "$stage/usr/share/doc/groundsurf-slope-stability" "$stage/usr/bin"
for f in GroundSurf-Slope-S056.html Selborne-teaching-section.json GroundSurf-Selborne-Tutorial-Notes.md verification.md; do
  install -m 644 "$repo/$f" "$stage/usr/share/groundsurf-slope-stability/$f"
done
install -m 644 "$repo/assets/groundsurf.svg" "$stage/usr/share/icons/hicolor/scalable/apps/groundsurf-slope-stability.svg"
install -m 755 "$repo/packaging/linux/groundsurf-slope-stability" "$stage/usr/bin/groundsurf-slope-stability"
install -m 644 "$repo/packaging/linux/groundsurf-slope-stability.desktop" "$stage/usr/share/applications/groundsurf-slope-stability.desktop"
install -m 644 "$repo/packaging/linux/README.txt" "$stage/usr/share/doc/groundsurf-slope-stability/README"
size=$(du -sk "$stage/usr" | cut -f1)
cat > "$stage/DEBIAN/control" <<EOF
Package: groundsurf-slope-stability
Version: $version
Section: science
Priority: optional
Architecture: all
Maintainer: GroundSurf <317638002+wtzet-eng@users.noreply.github.com>
Installed-Size: $size
Depends: xdg-utils
Homepage: https://groundsurf.net/slope/
Description: GroundSurf Slope Stability offline research preview
 Interactive browser-based slope stability and geological uncertainty
 investigation. Includes the Selborne geological teaching model and notes.
 Requires an existing modern graphical web browser. Not engineering
 design software qualified for site safety decisions.
EOF
(cd "$stage" && find usr -type f -print | LC_ALL=C sort | xargs md5sum > DEBIAN/md5sums)
# Fixed source date for reproducible packaging of the unchanged S0.5.6 payload.
SOURCE_DATE_EPOCH=1797291000
export SOURCE_DATE_EPOCH
find "$stage" -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
mkdir -p "$(dirname "$output")"
dpkg-deb --root-owner-group -Zxz -z9 --build "$stage" "$output"
