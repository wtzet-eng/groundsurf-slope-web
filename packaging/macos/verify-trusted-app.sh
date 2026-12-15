#!/bin/bash
# Fail-closed verification for a final, extracted, Developer ID-signed .app.
# This script never modifies an application or Gatekeeper policy.
set -euo pipefail
if [ "$#" -ne 3 ]; then echo "Usage: bash verify-trusted-app.sh APP_PATH TEAM_ID arm64|x86_64" >&2; exit 2; fi
app=$1; team=$2; arch=$3
[[ "$team" =~ ^[A-Z0-9]{10}$ ]] || { echo "Invalid expected Apple Team ID" >&2; exit 2; }
[[ "$arch" = arm64 || "$arch" = x86_64 ]] || exit 2
[[ -d "$app" && "$app" = *.app && ! -L "$app" ]] || { echo "Expected extracted .app directory" >&2; exit 2; }
codesign --verify --deep --strict --verbose=2 "$app"
info=$(codesign --display --verbose=4 "$app" 2>&1)
grep -q '^Authority=Developer ID Application:' <<< "$info" || { echo "REJECT: missing trusted Developer ID Application signature" >&2; exit 1; }
grep -Fxq "TeamIdentifier=$team" <<< "$info" || { echo "REJECT: unexpected signing team" >&2; exit 1; }
grep -Eq '^CodeDirectory .*flags=.*\(.*runtime.*\)' <<< "$info" || { echo "REJECT: missing hardened runtime" >&2; exit 1; }
grep -q '^Timestamp=' <<< "$info" || { echo "REJECT: missing secure timestamp" >&2; exit 1; }
exe=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$app/Contents/Info.plist")
[[ "$exe" != */* && -n "$exe" ]] || exit 1
lipo "$app/Contents/MacOS/$exe" -verify_arch "$arch"
xcrun stapler validate "$app"
spctl --assess --type execute --verbose=4 "$app"
echo "PASS Developer ID, expected team, hardened runtime, timestamp, architecture, notarization ticket and Gatekeeper assessment."
