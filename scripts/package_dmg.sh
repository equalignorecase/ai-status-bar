#!/bin/bash
# Builds a universal AI Status Bar.app and packs it into dist/AI-Status-Bar.dmg.
#
# The app is signed ad hoc, not notarized, so macOS asks people to allow it in
# System Settings the first time they open it.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
derived="$root/DerivedData-Release"
app="$derived/Build/Products/Release/AI Status Bar.app"
output="$root/dist/AI-Status-Bar.dmg"
stage="$(mktemp -d "${TMPDIR:-/tmp}/aistatusbar-dmg.XXXXXX")"
trap 'rm -rf "$stage"' EXIT

xcodebuild \
    -quiet \
    -project "$root/AIStatusBar.xcodeproj" \
    -scheme AIStatusBar \
    -configuration Release \
    -destination 'generic/platform=macOS' \
    -derivedDataPath "$derived" \
    ARCHS='arm64 x86_64' \
    ONLY_ACTIVE_ARCH=NO \
    ENABLE_HARDENED_RUNTIME=NO \
    CODE_SIGN_IDENTITY=- \
    build

/usr/bin/ditto "$app" "$stage/AI Status Bar.app"
# The MIT License asks for its notices to travel with every copy.
cp "$root/LICENSE" "$root/NOTICE" "$stage/AI Status Bar.app/Contents/Resources/"
/usr/bin/codesign --force --sign - "$stage/AI Status Bar.app"
/usr/bin/codesign --verify --deep --strict "$stage/AI Status Bar.app"
ln -s /Applications "$stage/Applications"

mkdir -p "$(dirname "$output")"
/usr/bin/hdiutil create -quiet -ov -volname 'AI Status Bar' \
    -srcfolder "$stage" -fs HFS+ -format UDZO "$output"
/usr/bin/hdiutil verify -quiet "$output"
printf 'Created %s\n' "$output"
