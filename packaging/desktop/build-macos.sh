#!/bin/bash
# Native internal evaluation only; never bypass Gatekeeper.
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
[[ $(uname -s) == Darwin ]]
case $(uname -m) in arm64) arch=arm64;; x86_64) arch=x64;; *) exit 2;; esac
out=${1:-"$repo/macos-dist"}; mkdir -p "$out"; out=$(cd "$out" && pwd)
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
runtime="electron-v45.7.0-darwin-$arch.zip"
curl -fsSL --retry 3 --max-time 300 "https://github.com/electron/electron/releases/download/v45.7.0/$runtime" -o "$work/$runtime"
(cd "$work"; grep -F "*$runtime" "$repo/packaging/desktop/macos-runtime.sha256" | shasum -a 256 -c -)
mkdir "$work/unpacked"; ditto -x -k "$work/$runtime" "$work/unpacked"
app="$work/unpacked/GroundSurf Slope Stability.app"; mv "$work/unpacked/Electron.app" "$app"
resources="$app/Contents/Resources"; payload="$resources/app"; mkdir -p "$payload"
for f in main.cjs package.json; do install -m 644 "$repo/packaging/desktop/$f" "$payload/$f"; done
for f in GroundSurf-Slope-S056.html Selborne-teaching-section.json GroundSurf-Selborne-Tutorial-Notes.md verification.md; do install -m 644 "$repo/$f" "$payload/$f"; done
install -m 644 "$repo/assets/groundsurf.svg" "$payload/groundsurf.svg"
printf '%s  %s\n' 39b6d54471aea5bdeccc151b9f7f9799ed4bffc76163b1867471aaab710ed6ef "$payload/GroundSurf-Slope-S056.html" | shasum -a 256 -c -
for f in LICENSE LICENSES.chromium.html; do if [[ -f "$work/unpacked/$f" ]]; then cp "$work/unpacked/$f" "$resources/$f"; fi; test -f "$resources/$f"; done
plist="$app/Contents/Info.plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleIdentifier net.groundsurf.slope' "$plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleName GroundSurf Slope Stability' "$plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleDisplayName GroundSurf Slope Stability' "$plist" || /usr/libexec/PlistBuddy -c 'Add :CFBundleDisplayName string GroundSurf Slope Stability' "$plist"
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
archive="$out/GroundSurf-Slope-S056-macOS-$arch-INTERNAL-EVALUATION.zip"
ditto -c -k --sequesterRsrc --keepParent "$app" "$archive"
mkdir "$work/check"; ditto -x -k "$archive" "$work/check"
check="$work/check/GroundSurf Slope Stability.app"
codesign --verify --deep --strict "$check"
cmp "$repo/GroundSurf-Slope-S056.html" "$check/Contents/Resources/app/GroundSurf-Slope-S056.html"
"$check/Contents/MacOS/Electron" > "$out/startup.log" 2>&1 & pid=$!
for i in {1..15}; do sleep 1; kill -0 "$pid" || { cat "$out/startup.log"; exit 1; }; done
kill "$pid"; wait "$pid" || true
(cd "$out"; shasum -a 256 "$(basename "$archive")" > SHA256SUMS.txt)
printf 'Native startup survival check passed; no UI, installation or scientific calculation qualification. Ad-hoc signature only; not notarized. Do not distribute as a public installer.\n' > "$out/TEST-STATUS.txt"
