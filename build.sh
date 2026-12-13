#!/bin/bash
# Builds a universal (Apple silicon + Intel) KidLock.app and opens it.
set -e
cd "$(dirname "$0")"
rm -rf KidLock.app
mkdir -p KidLock.app/Contents/MacOS KidLock.app/Contents/Resources
TMP=$(mktemp -d)
for ARCH in arm64 x86_64; do
  swiftc -O -target $ARCH-apple-macos13.0 KidLock.swift -o "$TMP/$ARCH"
done
lipo -create "$TMP/arm64" "$TMP/x86_64" -output KidLock.app/Contents/MacOS/KidLock
rm -rf "$TMP"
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
SIGN_ID="${SIGN_ID:--}"   # "-" means a free, local-only signature
if [ "$SIGN_ID" = "-" ]; then
  codesign --force --sign - KidLock.app
else
  codesign --force --options runtime --timestamp --sign "$SIGN_ID" KidLock.app
fi
[ -n "$NO_OPEN" ] || open KidLock.app
echo "Built KidLock.app"
