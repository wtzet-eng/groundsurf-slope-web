#!/bin/bash
# Native internal evaluation only; never bypass Gatekeeper.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
[[ $(uname -s) == Darwin ]]
case $(uname -m) in arm64) arch=arm64;; x86_64) arch=x64;; *) exit 2;; esac
kind=${2:?Specify gpr or thermal}
case "$kind" in
 gpr) name='GroundSurf GPR Processing'; bundle=net.groundsurf.gpr; release=GroundSurf-GPR-beta2;;
 thermal) name='GroundSurf Thermal'; bundle=net.groundsurf.thermal; release=GroundSurf-Thermal-J1;;
 *) exit 2;;
esac
source="$repo/macos-payloads/$kind"
test -f "$source/main.cjs"
out=${1:-"$repo/macos-dist"}; mkdir -p "$out"; out=$(cd "$out" && pwd)
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
runtime="electron-v45.4.1-darwin-$arch.zip"
curl -fsSL --retry 3 --max-time 300 "https://github.com/electron/electron/releases/download/v45.4.1/$runtime" -o "$work/$runtime"
(cd "$work"; grep -F "*$runtime" "$repo/packaging/family/gpr-macos-runtime.sha256" | shasum -a 256 -c -)
mkdir "$work/unpacked"; ditto -x -k "$work/$runtime" "$work/unpacked"
app="$work/unpacked/$name.app"; mv "$work/unpacked/Electron.app" "$app"
resources="$app/Contents/Resources"; payload="$resources/app"; mkdir -p "$payload"
cp -R "$source/." "$payload/"
diff -qr "$source" "$payload"
for f in LICENSE LICENSES.chromium.html; do if [[ -f "$work/unpacked/$f" ]]; then cp "$work/unpacked/$f" "$resources/$f"; fi; test -f "$resources/$f"; done
plist="$app/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier $bundle" "$plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleName $name" "$plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName $name" "$plist" || /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string $name" "$plist"
# Local CI signature only, not a trusted distribution signature.
# Sign nested Mach-O code, helper bundles and framework before the outer bundle.
# Retain any existing entitlements; no Gatekeeper override or security bypass.
while IFS= read -r -d '' component; do
  # Bundle main binaries must be signed with their containing bundle, after
  # loose helper code has been signed. Signing the framework binary first
  # makes codesign validate an unsigned app_shim_loader on Intel.
  case "$component" in
    */Electron\ Framework.framework/Versions/*/Electron\ Framework|*/Contents/MacOS/*) continue ;;
  esac
  if file -b "$component" | grep -q 'Mach-O'; then
    codesign --force --sign - --timestamp=none --preserve-metadata=entitlements "$component"
  fi
done < <(find "$app/Contents/Frameworks" -type f -print0)
while IFS= read -r -d '' helper; do
  codesign --force --sign - --timestamp=none --preserve-metadata=entitlements "$helper"
done < <(find "$app/Contents/Frameworks" -depth -type d \( -name '*.app' -o -name '*.framework' \) -print0)
codesign --force --sign - --timestamp=none --preserve-metadata=entitlements "$app"
codesign --verify --deep --strict --verbose=2 "$app"
file "$app/Contents/MacOS/Electron"
/usr/libexec/PlistBuddy -c 'Print :LSMinimumSystemVersion' "$plist" || true
archive="$out/$release-macOS-$arch-INTERNAL-EVALUATION.zip"
ditto -c -k --sequesterRsrc --keepParent "$app" "$archive"
mkdir "$work/check"; ditto -x -k "$archive" "$work/check"
check="$work/check/$name.app"
codesign --verify --deep --strict "$check"
diff -qr "$source" "$check/Contents/Resources/app"
# Disposable test profile only; never terminate an existing user's application.
"$check/Contents/MacOS/Electron" --user-data-dir="$work/test-profile" > "$out/startup.log" 2>&1 & pid=$!
for i in {1..15}; do sleep 1; kill -0 "$pid" || { cat "$out/startup.log"; exit 1; }; done
# GPR's ordinary confirmation dialog may defer termination. Bound CI cleanup.
kill "$pid" 2>/dev/null || true
for i in {1..5}; do kill -0 "$pid" 2>/dev/null || break; sleep 1; done
if kill -0 "$pid" 2>/dev/null; then
  printf '%s\n' 'QA-only process cleanup: normal termination deferred; forced cleanup of temporary-profile test process.' >> "$out/startup.log"
  kill -KILL "$pid" 2>/dev/null || true
fi
wait "$pid" || true
(cd "$out"; shasum -a 256 "$(basename "$archive")" > SHA256SUMS.txt)
printf 'Native startup survival check passed; no UI, normal shutdown, installation or scientific calculation qualification. Ad-hoc signature only; not notarized. Do not distribute as a public installer.\n' > "$out/TEST-STATUS.txt"
