#!/bin/zsh
# Publish only after a copied application passes checks with the image detached.
set -euo pipefail
out="${0:A:h:h:h}"
name='EuroTalk Finnish — Talk Now'
sourceApp="$out/$name.app"
codesign --verify --deep --strict "$sourceApp"
stage=$(mktemp -d "$out/.package.XXXXXXXX")
mounted=0
cleanup() {
  if (( mounted )); then hdiutil detach "$stage/mount" || return 1; fi
  rm -rf "$stage"
}
trap cleanup EXIT
mkdir "$stage/image" "$stage/mount" "$stage/install"
cp -cR "$sourceApp" "$stage/image/" || ditto "$sourceApp" "$stage/image/$name.app"
ln -s /Applications "$stage/image/Applications"
hdiutil create -volname "$name" -srcfolder "$stage/image" -format UDZO "$stage/release.dmg"
hdiutil verify "$stage/release.dmg" >/dev/null
hdiutil attach -nobrowse -readonly -mountpoint "$stage/mount" "$stage/release.dmg"
mounted=1
[[ "$(readlink "$stage/mount/Applications")" == /Applications ]]
installed="$stage/install/$name.app"
ditto "$stage/mount/$name.app" "$installed"
hdiutil detach "$stage/mount"
mounted=0
codesign --verify --deep --strict "$installed"
cmp "$sourceApp/Contents/_CodeSignature/CodeResources" "$installed/Contents/_CodeSignature/CodeResources"
cd "$stage/install"
binary="$installed/Contents/MacOS/EuroTalk"
"$binary" --self-test "$stage/checks"
"$binary" --interaction-test
"$binary" --menu-wipe-test
"$binary" --lesson-wipe-test
"$binary" --panel-transition-test
"$binary" --login-transition-test
"$binary" --label-test "$stage/labels"
"$binary" --name-entry-test "$stage/names"
"$binary" --document-layout-test "$stage/documents"
"$binary" --learner-store-test "$stage/legacy-store"
"$binary" --profile-restart-test
"$binary" --journey-test
"$binary" --export-test "$stage/export"
cd "$out"
mv "$stage/release.dmg" "$out/$name.dmg"
