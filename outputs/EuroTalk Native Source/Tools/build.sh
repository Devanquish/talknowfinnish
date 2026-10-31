#!/bin/zsh
set -euo pipefail
project="${0:A:h:h}"
app="$project/../EuroTalk Finnish — Talk Now.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
xcrun swiftc -O -target arm64-apple-macosx13.0 -framework AppKit -framework AVFoundation "$project/Sources/"*.swift -o "$app/Contents/MacOS/EuroTalk"
cp -Rf "$project/Resources/." "$app/Contents/Resources/"
# Keep the complete original disc payload in native builds. It is large and
# therefore supplied through EUROTALK_DISC when rebuilding from a checkout.
if [[ -n "${EUROTALK_DISC:-}" && -d "$EUROTALK_DISC" ]]; then
  rm -rf "$app/Contents/Resources/Original Disc Data"
  mkdir -p "$app/Contents/Resources/Original Disc Data"
  cp -R "$EUROTALK_DISC/." "$app/Contents/Resources/Original Disc Data/"
fi
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd"><plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.eurotalk.talknow.finnish</string>
<key>CFBundleName</key><string>EuroTalk Finnish</string>
<key>CFBundleDisplayName</key><string>EuroTalk Finnish — Talk Now</string>
<key>CFBundleIconFile</key><string>TalkNow.icns</string>
<key>CFBundleExecutable</key><string>EuroTalk</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>NSHighResolutionCapable</key><true/>
<key>NSMicrophoneUsageDescription</key><string>Запись собственного произношения для сравнения с исходной записью курса.</string>
</dict></plist>
PLIST
codesign --force --sign - "$app"
