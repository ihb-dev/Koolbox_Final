#!/bin/bash
# Replace the __BUILD_VERSION__ placeholder in the built Flutter web service
# worker so browsers pick up the new app version after each deploy.
# Portable across macOS (BSD sed) and Linux (GNU sed).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SW_PATH="$SCRIPT_DIR/build/web/sw.js"

if [ ! -f "$SW_PATH" ]; then
  echo "admin_panel/build/web/sw.js not found - run 'flutter build web' first." >&2
  exit 1
fi

BUILD_VERSION=$(date +%s)
sed -i.bak "s/__BUILD_VERSION__/$BUILD_VERSION/g" "$SW_PATH" && rm -f "${SW_PATH}.bak"
echo "build/web/sw.js cache version updated to $BUILD_VERSION"

