#!/bin/sh
# Release IPA for TestFlight / the App Store. Always passes dart_defines.json: without it the app is built
# pointing at http://localhost:8000 with Google sign-in and the paid plan switched off (build 9, 7 Dec 2026).
set -e
cd "$(dirname "$0")/.."
[ -f dart_defines.json ] || { echo "dart_defines.json is missing (copy dart_defines.json.example)"; exit 1; }
grep -q '"API_URL": *"https://' dart_defines.json || { echo "API_URL in dart_defines.json is not an https address"; exit 1; }
flutter build ipa --release --dart-define-from-file=dart_defines.json --export-options-plist=ios/ExportOptions.plist "$@"
APP=build/ios/archive/Runner.xcarchive/Products/Applications/Runner.app/Frameworks/App.framework/App
URL=$(sed -n 's/.*"API_URL": *"\([^"]*\)".*/\1/p' dart_defines.json)
if ! strings "$APP" | grep -q "$URL"; then echo "ERROR: the build does not contain $URL"; exit 1; fi
echo "OK: build points at the live server."
