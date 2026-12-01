#!/usr/bin/env bash
# Puts new Google Sign-In OAuth client ids into dart_defines.json, then regenerates the iOS xcconfig
# (GIDClientID + reversed URL scheme). Create the clients first in Google Cloud Console, project zeebahealth:
#   APIs & Services → Credentials → Create credentials → OAuth client ID
#     Web application  (no origins needed)                      → WEB id: the server's token audience
#     iOS              bundle id com.zeebahealth.app             → IOS id
#     Android          package com.zeebahealth.app + SHA-1 of the signing key (debug and Play) → ANDROID id
#
# Usage: scripts/set_google_client_ids.sh <IOS_CLIENT_ID> <WEB_CLIENT_ID> [ANDROID_CLIENT_ID]
#
# The server must accept the new web id before a build with it ships: add it to GOOGLE_WEB_CLIENT_ID on Cloud Run
# (and Render) next to the old one, comma-separated.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEFINES="$ROOT/dart_defines.json"

if [[ $# -lt 2 ]]; then
  sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
fi
[[ -f "$DEFINES" ]] || cp "$ROOT/dart_defines.json.example" "$DEFINES"

python3 - "$DEFINES" "$1" "$2" "${3:-}" <<'PY'
import json, sys, pathlib
path, ios, web, android = pathlib.Path(sys.argv[1]), *sys.argv[2:5]
suffix = ".apps.googleusercontent.com"
for name, value in (("iOS", ios), ("web", web)) + ((("Android", android),) if android else ()):
    if not value.endswith(suffix):
        sys.exit(f"The {name} client id must end with {suffix}, got: {value!r}")
if ios == web:
    sys.exit("The iOS and web client ids must be different OAuth clients.")
data = json.loads(path.read_text())
data["GOOGLE_IOS_CLIENT_ID"] = ios
data["GOOGLE_WEB_CLIENT_ID"] = web
if android:
    data["GOOGLE_ANDROID_CLIENT_ID"] = android
path.write_text(json.dumps(data, indent=2) + "\n")
print(f"Updated {path}")
PY

"$ROOT/scripts/sync_google_signin_ios.sh"
echo "Now restart the app with --dart-define-from-file=dart_defines.json"
