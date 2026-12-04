#!/bin/bash
# Builds TestRQ.app (universal) and packages it into TestRQ.dmg. Run on a Mac.
set -euo pipefail
cd "$(dirname "$0")"

APP="TestRQ"
B="build"
rm -rf "$B" "$APP.dmg"
mkdir -p "$B/$APP.app/Contents/MacOS" "$B/$APP.app/Contents/Resources"

for ARCH in arm64 x86_64; do
  swiftc -parse-as-library -O -target "$ARCH-apple-macos12.0" "$APP.swift" -o "$B/$APP-$ARCH"
done
lipo -create "$B/$APP-arm64" "$B/$APP-x86_64" -output "$B/$APP.app/Contents/MacOS/$APP"
cp Info.plist "$B/$APP.app/Contents/Info.plist"

# Ad-hoc sign (no Apple developer account needed)
codesign --force --deep -s - "$B/$APP.app"

mkdir "$B/dmg"
cp -R "$B/$APP.app" "$B/dmg/"
ln -s /Applications "$B/dmg/Applications"
hdiutil create -volname "Test RQ" -srcfolder "$B/dmg" -ov -format UDZO "$APP.dmg"
echo "Built $APP.dmg"
