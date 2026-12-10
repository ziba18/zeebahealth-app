#!/bin/sh
# Release build for Android: an APK to put on a phone (default) or an app bundle for Google Play ("aab").
# Always passes dart_defines.json: without it the app is built pointing at http://localhost:8000 with Google
# sign-in and the paid plan switched off (the Gradle build also refuses that now).
#   scripts/build_android.sh          -> build/app/outputs/flutter-apk/app-release.apk
#   scripts/build_android.sh aab      -> build/app/outputs/bundle/release/app-release.aab
set -e
cd "$(dirname "$0")/.."
[ -f dart_defines.json ] || { echo "dart_defines.json is missing (copy dart_defines.json.example)"; exit 1; }
grep -q '"API_URL": *"https://' dart_defines.json || { echo "API_URL in dart_defines.json is not an https address"; exit 1; }
[ -f android/key.properties ] || echo "WARNING: android/key.properties is missing: this build is signed with the debug key."
KIND=apk
if [ "$1" = "aab" ]; then KIND=appbundle; shift; fi
flutter build "$KIND" --release --dart-define-from-file=dart_defines.json "$@"
