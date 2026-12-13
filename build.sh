#!/bin/bash
# Builds KidLock.app next to this script and opens it.
set -e
cd "$(dirname "$0")"
rm -rf KidLock.app
mkdir -p KidLock.app/Contents/MacOS KidLock.app/Contents/Resources
swiftc -O KidLock.swift -o KidLock.app/Contents/MacOS/KidLock
cp AppIcon.icns KidLock.app/Contents/Resources/
cat > KidLock.app/Contents/Info.plist <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>KidLock</string>
  <key>CFBundleIdentifier</key><string>local.kidlock</string>
  <key>CFBundleExecutable</key><string>KidLock</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.2</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign --force --sign - KidLock.app
open KidLock.app
echo "Built KidLock.app"
