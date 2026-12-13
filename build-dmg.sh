#!/bin/bash
# Creates KidLock.dmg.
# For sharing without macOS warnings, set both:
#   SIGN_ID="Developer ID Application: Your Name (TEAMID)"
#   NOTARY_PROFILE="kidlock-notary"
set -e
cd "$(dirname "$0")"

NO_OPEN=1 bash build.sh

STAGE=$(mktemp -d)
cp -R KidLock.app "$STAGE/"
ln -s /Applications "$STAGE/Applications"
rm -f KidLock.dmg
hdiutil create -volname KidLock -srcfolder "$STAGE" -ov -format UDZO KidLock.dmg
rm -rf "$STAGE"

if [ -n "$SIGN_ID" ] && [ "$SIGN_ID" != "-" ]; then
  codesign --force --timestamp --sign "$SIGN_ID" KidLock.dmg
  if [ -n "$NOTARY_PROFILE" ]; then
    xcrun notarytool submit KidLock.dmg --keychain-profile "$NOTARY_PROFILE" --wait
    xcrun stapler staple KidLock.dmg
  fi
fi

echo "Created $(pwd)/KidLock.dmg"
