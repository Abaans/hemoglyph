#!/bin/sh
# Rebuilds the brand files from brand/mark.gly and brand/wordmark.gly. Needs rsvg-convert, and iconutil on macOS.
# usage: scripts/brand.sh path/to/glyphemia
set -eu
cd "$(dirname "$0")/.."
bin=${1:?usage: scripts/brand.sh path/to/glyphemia}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

d=$("$bin" render brand/mark.gly mark --look filled --format path)
mark() { printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="%s" fill-rule="evenodd" d="%s"/></svg>\n' "$1" "$d"; }
mark '#E3262B' > brand/mark.svg
mark '#F6EEE6' > brand/mark-bone.svg

letters=$("$bin" render brand/wordmark.gly letters --look filled --format path)
drop=$("$bin" render brand/wordmark.gly drop --look filled --format path)
word() { printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 23 138 31"><title>glyphemia</title><path fill="%s" fill-rule="evenodd" d="%s"/><path fill="%s" d="%s"/></svg>\n' "$1" "$letters" "$2" "$drop"; }
word '#F6EEE6' '#FF4238' > brand/wordmark-dark.svg
word '#2A0D10' '#C9202A' > brand/wordmark-light.svg

# The tile is Apple's 1024 grid: an 824 square with a continuous corner.
cat > brand/icon.svg <<SVG
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <defs>
    <linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2A1214"/><stop offset="1" stop-color="#0E0607"/></linearGradient>
    <linearGradient id="b" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FF5A4A"/><stop offset="1" stop-color="#D3161F"/></linearGradient>
  </defs>
  <path fill="url(#g)" d="M100 372C100 236 104 188 146 146S236 100 372 100H652C788 100 836 104 878 146S924 236 924 372V652C924 788 920 836 878 878S788 924 652 924H372C236 924 188 920 146 878S100 788 100 652Z"/>
  <g transform="translate(176 164) scale(28)"><path fill="url(#b)" fill-rule="evenodd" d="$d"/></g>
</svg>
SVG

if command -v iconutil >/dev/null; then
    mkdir "$work/icon.iconset"
    for s in 16 32 128 256 512; do
        rsvg-convert -w $s -h $s brand/icon.svg -o "$work/icon.iconset/icon_${s}x${s}.png"
        rsvg-convert -w $((s * 2)) -h $((s * 2)) brand/icon.svg -o "$work/icon.iconset/icon_${s}x${s}@2x.png"
    done
    iconutil -c icns "$work/icon.iconset" -o brand/Glyphemia.icns
fi
