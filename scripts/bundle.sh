#!/usr/bin/env bash
# Builds "OctoSwitch.app" into ./build. Pass --install to copy it to /Applications.
set -euo pipefail
cd "$(dirname "$0")/.."

APP="build/OctoSwitch.app"
swift build -c release
BIN="$(swift build -c release --show-bin-path)/OctoSwitch"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/OctoSwitch"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>OctoSwitch</string>
  <key>CFBundleDisplayName</key><string>OctoSwitch</string>
  <key>CFBundleIdentifier</key><string>com.octoswitch.OctoSwitch</string>
  <key>CFBundleExecutable</key><string>OctoSwitch</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
# Signing identity. A certificate gives the app a stable identity, so Keychain "Always Allow"
# survives rebuilds. Ad-hoc signing ("-") ties Keychain access to one exact build, and every rebuild
# prompts again. Order: $OCTOSWITCH_SIGN_IDENTITY (name or SHA-1, "-" for ad-hoc), then the
# "OctoSwitch Local Signing" certificate from scripts/make-signing-cert.sh, then ad-hoc.
LOCAL_CERT="OctoSwitch Local Signing"
IDENTITY="${OCTOSWITCH_SIGN_IDENTITY:-}"
if [[ -z "$IDENTITY" ]] && security find-identity -v -p codesigning 2>/dev/null | grep -qF "\"$LOCAL_CERT\""; then
  IDENTITY="$LOCAL_CERT"
fi
if [[ -z "$IDENTITY" || "$IDENTITY" == "-" ]]; then
  echo "Signing ad-hoc. Rebuilds will trigger Keychain prompts; run scripts/make-signing-cert.sh to avoid them."
  codesign --force --sign - --identifier com.octoswitch.OctoSwitch "$APP"
else
  echo "Signing with \"$IDENTITY\""
  codesign --force --sign "$IDENTITY" --identifier com.octoswitch.OctoSwitch "$APP"
fi
echo "Built $APP"

if [[ "${1:-}" == "--install" ]]; then
  osascript -e 'quit app "OctoSwitch"' 2>/dev/null || true
  rm -rf "/Applications/OctoSwitch.app"
  cp -R "$APP" /Applications/
  echo "Installed to /Applications/OctoSwitch.app"
fi
