#!/bin/bash

set -e

LATEST_TAG=$(git describe --tags --abbrev=0 2>/dev/null || echo "v1.0.5")
VERSION=${LATEST_TAG#v}
BUILD_NUMBER=$(git rev-list --count HEAD)

echo "Updating version to: $VERSION (build $BUILD_NUMBER)"

for PLIST in "Sources/ScheduleApp/Info.plist" "Sources/ScheduleWidget/Info.plist"; do
  /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$PLIST" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :CFBundleShortVersionString string $VERSION" "$PLIST"
  
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUILD_NUMBER" "$PLIST" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :CFBundleVersion string $BUILD_NUMBER" "$PLIST"
  
  echo "Updated $PLIST"
done

echo "Version updated successfully"
