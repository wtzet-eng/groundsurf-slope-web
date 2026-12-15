#!/bin/sh
set -eu
repo=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
runtime=${ELECTRON_DIST:?Set ELECTRON_DIST to verified Electron v45.7.0 Windows x64}
nsis=${MAKENSIS:?Set MAKENSIS to the NSIS compiler}
test "$(cat "$runtime/version" | tr -d '\r\n')" = 45.7.0
test -f "$runtime/electron.exe"
out=${1:-"$repo/downloads/GroundSurf-Slope-S056-Windows-Desktop-Setup.exe"}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
stage="$tmp/payload"
mkdir -p "$stage"
cp -a "$runtime/." "$stage/"
mv "$stage/electron.exe" "$stage/GroundSurf-Slope.exe"
base="$stage/resources/app"
mkdir -p "$base"
for f in main.cjs package.json; do install -m 644 "$repo/packaging/desktop/$f" "$base/$f"; done
for f in GroundSurf-Slope-S056.html Selborne-teaching-section.json GroundSurf-Selborne-Tutorial-Notes.md verification.md; do
  install -m 644 "$repo/$f" "$base/$f"
done
install -m 644 "$repo/assets/groundsurf.svg" "$base/groundsurf.svg"
printf '%s\n' 'GroundSurf Slope Stability Desktop S0.5.6' > "$stage/GroundSurf-Desktop.marker"
cat > "$stage/README.txt" <<'README'
GroundSurf Slope Stability S0.5.6 — Windows desktop evaluation
Launch GroundSurf Slope Stability Desktop from the Start menu.
Standalone Electron 45.7.0 application, no external browser required.
F11 toggles full screen. Save investigation results before closing.
Selborne teaching files: resources/app/
Unsigned evaluation installer. Native Windows testing outstanding.
Educational research preview, not qualified engineering design software.
README
python3 - "$stage" "$tmp/uninstall.nsh" <<'PY'
import pathlib,sys
stage=pathlib.Path(sys.argv[1])
with open(sys.argv[2],'w') as f:
    files=sorted(p for p in stage.rglob('*') if p.is_file())
    dirs=sorted((p for p in stage.rglob('*') if p.is_dir()),key=lambda p:len(p.parts),reverse=True)
    for p in files:
        f.write('Delete "$INSTDIR\\'+str(p.relative_to(stage)).replace('/','\\')+'"\n')
    for p in dirs:
        f.write('RMDir "$INSTDIR\\'+str(p.relative_to(stage)).replace('/','\\')+'"\n')
PY
mkdir -p "$(dirname "$out")"
"$nsis" -NOCONFIG "-DOUTPUT=$out" "-DSTAGE=$stage" "-DUNINSTALL_LIST=$tmp/uninstall.nsh" "$repo/packaging/desktop/windows-desktop.nsi"
