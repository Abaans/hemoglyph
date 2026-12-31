#!/bin/sh
# Rebuilds the brand files from brand/mark.gly and brand/wordmark.gly. Needs rsvg-convert, and iconutil on macOS.
# usage: scripts/brand.sh path/to/hemoglyph
set -eu
cd "$(dirname "$0")/.."
bin=${1:?usage: scripts/brand.sh path/to/hemoglyph}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

d=$("$bin" render brand/mark.gly mark --look filled --format path)
mark() { printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="%s" fill-rule="evenodd" d="%s"/></svg>\n' "$1" "$d"; }
mark '#A4060F' > brand/mark.svg
mark '#FAFAF9' > brand/mark-bone.svg

letters=$("$bin" render brand/wordmark.gly letters --look filled --format path)
drawn=$("$bin" render brand/wordmark.gly drawn --look filled --format path)
solid=$("$bin" render brand/wordmark.gly solid --look filled --format path)
word() { printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 23 140.42 31"><title>hemoglyph</title><path fill="%s" fill-rule="evenodd" d="%s"/><path fill="%s" fill-rule="evenodd" d="%s"/><path fill="%s" fill-rule="evenodd" d="%s"/></svg>\n' "$1" "$letters" "$1" "$drawn" "$2" "$solid"; }
word '#FAFAF9' '#E0202B' > brand/wordmark-dark.svg
word '#1B0508' '#A4060F' > brand/wordmark-light.svg

# The app icon, on Apple's 1024 grid, is drawn by hand in brand/icon.svg.
# brand/icon-small.svg leaves out the curve handles and thickens the line, for 16 and 32 pixels.
tile() { if [ "$1" -le 32 ]; then from=brand/icon-small.svg; else from=brand/icon.svg; fi; rsvg-convert -w "$1" -h "$1" "$from" -o "$2"; }
if command -v iconutil >/dev/null; then
    mkdir "$work/icon.iconset"
    for s in 16 32 128 256 512; do
        tile $s "$work/icon.iconset/icon_${s}x${s}.png"
        tile $((s * 2)) "$work/icon.iconset/icon_${s}x${s}@2x.png"
    done
    iconutil -c icns "$work/icon.iconset" -o brand/Hemoglyph.icns
fi
