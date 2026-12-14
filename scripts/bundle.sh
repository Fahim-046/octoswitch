#!/usr/bin/env bash
# Builds "GH Token Manager.app" into ./build. Pass --install to copy it to /Applications.
set -euo pipefail
cd "$(dirname "$0")/.."

APP="build/GH Token Manager.app"
swift build -c release
BIN="$(swift build -c release --show-bin-path)/GHTokenManager"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/GHTokenManager"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>GH Token Manager</string>
  <key>CFBundleDisplayName</key><string>GH Token Manager</string>
  <key>CFBundleIdentifier</key><string>com.ghtm.GHTokenManager</string>
  <key>CFBundleExecutable</key><string>GHTokenManager</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
codesign --force --sign - --identifier com.ghtm.GHTokenManager "$APP"
echo "Built $APP"

if [[ "${1:-}" == "--install" ]]; then
  osascript -e 'quit app "GH Token Manager"' 2>/dev/null || true
  rm -rf "/Applications/GH Token Manager.app"
  cp -R "$APP" /Applications/
  echo "Installed to /Applications/GH Token Manager.app"
fi
