#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
stage=$(mktemp -d)
mounted=0
cleanup() {
    if (( mounted )); then hdiutil detach "$stage/mount" || return 1; fi
    rm -rf "$stage"
}
trap cleanup EXIT
mkdir "$stage/mount"
name='EuroTalk Finnish — Talk Now'
hdiutil attach -nobrowse -readonly -mountpoint "$stage/mount" "${1:-../$name.dmg}" >/dev/null
mounted=1
export EUROTALK_PREVIOUS_APP="$stage/$name.app"
ditto "$stage/mount/$name.app" "$EUROTALK_PREVIOUS_APP"
hdiutil detach "$stage/mount"
mounted=0
codesign --verify --deep --strict "$EUROTALK_PREVIOUS_APP"
cmp "../$name.app/Contents/MacOS/EuroTalk" "$EUROTALK_PREVIOUS_APP/Contents/MacOS/EuroTalk"
python3 Tools/quick_check.py --profile-upgrade-test --profile-restart-test
