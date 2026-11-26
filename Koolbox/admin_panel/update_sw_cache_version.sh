#!/bin/bash
# This script replaces the __BUILD_VERSION__ placeholder in build/web/sw.js with the current timestamp
SW_PATH="/Users/menilradadiya/Documents/GitHub/Go4Food/admin_panel/build/web/sw.js"
BUILD_VERSION=$(date +%s)
sed -i '' "s/__BUILD_VERSION__/$BUILD_VERSION/g" "$SW_PATH"
echo "build/web/sw.js cache version updated to $BUILD_VERSION"
