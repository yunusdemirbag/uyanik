#!/bin/sh
# Uyanik.app'i derler: ./build.sh  →  build/Uyanik.app
set -e
cd "$(dirname "$0")"
APP="build/Uyanik.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Icon/Uyanik.icns "$APP/Contents/Resources/Uyanik.icns"
cp Info.plist "$APP/Contents/Info.plist"
swiftc -O -target arm64-apple-macos13.0 Sources/main.swift -o build/Uyanik-arm64
swiftc -O -target x86_64-apple-macos13.0 Sources/main.swift -o build/Uyanik-x86_64
lipo -create build/Uyanik-arm64 build/Uyanik-x86_64 -output "$APP/Contents/MacOS/Uyanik"
rm build/Uyanik-arm64 build/Uyanik-x86_64
codesign --force --sign - "$APP"
echo "Hazır: $APP"
