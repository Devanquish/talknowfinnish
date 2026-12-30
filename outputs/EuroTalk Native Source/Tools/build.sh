#!/bin/zsh
set -euo pipefail
project="${0:A:h:h}"
output="$project/../EuroTalk Finnish — Talk Now.app"
disc="${EUROTALK_DISC:-$project/../EuroTalk Data/Disc}"
if [[ -z "${EUROTALK_DISC:-}" && ! -d "$disc" ]]; then
  disc="$output/Contents/Resources/Original Disc Data"
fi
[[ -f "$disc/data/sources/sources.TXT" ]] || { echo "Set EUROTALK_DISC to the extracted disc root" >&2; exit 1; }
stage=$(mktemp -d "$project/../.native-build.XXXXXXXX")
app="$stage/${output:t}"
cleanup() {
  if [[ ! -e "$output" && -d "$stage/previous.app" ]]; then
    mv "$stage/previous.app" "$output" || return 1
  fi
  rm -rf "$stage"
}
trap cleanup EXIT
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
xcrun swiftc -j 4 -O -target arm64-apple-macosx13.0 -framework AppKit -framework AVFoundation "$project/Sources/"*.swift -o "$app/Contents/MacOS/EuroTalk"
# Only the four numbered presenter folders appear in video/manifest.json.
rsync -a --exclude='/video/m/' --exclude='/video/f/' --exclude='/Original Disc Data/' "$project/Resources/" "$app/Contents/Resources/"
ditto "$disc" "$app/Contents/Resources/Original Disc Data"
# Preserve the original PCM track alongside the decoded Frank frames.
ffmpeg -nostdin -v error -y -i "$disc/data/interface/body/easy/frank.avi" -map 0:a:0 -c:a copy "$app/Contents/Resources/audio/body-frank.wav"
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
codesign --verify --deep --strict "$app"
# Keep the existing app available until the new bundle has passed validation.
if [[ -e "$output" ]]; then mv "$output" "$stage/previous.app"; fi
mv "$app" "$output"
