#!/bin/sh
# Scheme pre-action wrapper: Xcode does not always inject FLUTTER_* from
# Generated.xcconfig into "Run Prepare Flutter Framework Script" (especially when
# the project path contains a space). Load them here, then run Flutter's prepare.
set -e
GENERATED="$(CDPATH= cd -- "$(dirname "$0")" && pwd)/Generated.xcconfig"
if [ ! -f "$GENERATED" ]; then
  echo "error: Missing Flutter/Generated.xcconfig. Run: flutter build ios --config-only" >&2
  exit 1
fi

# Read KEY=value lines without breaking on spaces in values.
while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in
    ''|\#*) continue ;;
  esac
  key=${line%%=*}
  value=${line#*=}
  case "$key" in
    FLUTTER_ROOT|FLUTTER_APPLICATION_PATH|FLUTTER_BUILD_DIR|FLUTTER_BUILD_NAME|FLUTTER_BUILD_NUMBER|FLUTTER_TARGET|FLUTTER_FRAMEWORK_SWIFT_PACKAGE_PATH)
      # Do not quote assignment RHS in a way that strips spaces; export as-is.
      export "$key=$value"
      ;;
  esac
done < "$GENERATED"

if [ -z "${FLUTTER_ROOT:-}" ]; then
  echo "error: FLUTTER_ROOT missing from Generated.xcconfig. Run: flutter build ios --config-only" >&2
  exit 1
fi

# Xcode normally sets these; keep safe defaults for local smoke tests.
: "${CONFIGURATION:=Debug}"
export CONFIGURATION

exec /bin/sh "$FLUTTER_ROOT/packages/flutter_tools/bin/xcode_backend.sh" prepare
