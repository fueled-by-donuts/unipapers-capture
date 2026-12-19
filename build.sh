#!/bin/bash
# Build UnipapersCapture.app and install it to ~/Applications
set -euo pipefail
cd "$(dirname "$0")"
APP=build/UnipapersCapture.app
rm -rf build
mkdir -p "$APP/Contents/MacOS"
cp src/Info.plist "$APP/Contents/Info.plist"
swiftc -O src/UnipapersCapture.swift -o "$APP/Contents/MacOS/UnipapersCapture" \
  -framework AppKit -framework Carbon -framework Speech -framework AVFoundation
codesign --force --sign - "$APP"
rm -rf ~/Applications/UnipapersCapture.app
mkdir -p ~/Applications
cp -R "$APP" ~/Applications/
echo "Installed ~/Applications/UnipapersCapture.app"
