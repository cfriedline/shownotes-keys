#!/bin/sh
set -eu

app=$1
output=$2
icon="$app/Contents/Resources/AppIcon.icns"
work=$(mktemp -d "$PWD/.build/dmg.XXXXXX")
volume="$work/volume"
mounted=false

cleanup() {
    if [ "$mounted" = true ]; then
        hdiutil detach "$volume" || return 1
    fi
    rm -rf "$work"
}
trap cleanup EXIT

mkdir "$work/stage" "$volume"
ditto "$app" "$work/stage/ShowNotes Keys.app"
ln -s /Applications "$work/stage/Applications"
swift Scripts/InstallerBackground.swift "$work"
tiffutil -cathidpicheck "$work/install-1.tiff" "$work/install-2.tiff" -out "$work/stage/.background.tiff"
cp "$icon" "$work/stage/.VolumeIcon.icns"

# Mark the actual volume root before compressing the image.
hdiutil create -volname "ShowNotes Keys" -srcfolder "$work/stage" -format UDRW "$work/writable.dmg"
hdiutil attach -nobrowse -mountpoint "$volume" "$work/writable.dmg"
mounted=true
xcrun SetFile -a C "$volume"
uv run --no-project --script Scripts/layout.py "$volume"
hdiutil detach "$volume"
mounted=false
hdiutil convert "$work/writable.dmg" -format UDZO -o "$work/final.dmg"
hdiutil verify "$work/final.dmg"

# Finder stores the file icon separately from the mounted volume icon.
swift Scripts/SetDiskIcon.swift "$icon" "$work/final.dmg"
mv -f "$work/final.dmg" "$output"

# Preserve Finder metadata when transferring the disk image via a web download.
(cd "$(dirname "$output")" && ditto -c -k --sequesterRsrc "${output##*/}" "${output##*/}.zip")
