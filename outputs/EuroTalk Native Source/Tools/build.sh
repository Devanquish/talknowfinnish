#!/bin/zsh
set -euo pipefail
project="${0:A:h:h}"
app="$project/../EuroTalk Finnish — Talk Now.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
xcrun swiftc -O -target arm64-apple-macosx13.0 -framework AppKit -framework AVFoundation "$project/Sources/"*.swift -o "$app/Contents/MacOS/EuroTalk"
cp -R "$project/Resources/." "$app/Contents/Resources/"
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
