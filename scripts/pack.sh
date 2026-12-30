#!/bin/sh
# Packs a built command with its library, the way install.sh expects it.
# usage: scripts/pack.sh BINARY KIND, as in: scripts/pack.sh build/hemoglyph macos-arm64
set -eu
binary=$1; kind=$2
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/hemoglyph/bin" "$tmp/hemoglyph/share/hemoglyph" "$root/dist"
cp "$binary" "$tmp/hemoglyph/bin/hemoglyph"
chmod 755 "$tmp/hemoglyph/bin/hemoglyph"
cp -R "$root/library" "$tmp/hemoglyph/share/hemoglyph/library"
cp "$root/LICENSE" "$tmp/hemoglyph/"
file=hemoglyph-$kind.tar.gz
COPYFILE_DISABLE=1 tar -czf "$root/dist/$file" -C "$tmp" hemoglyph
cd "$root/dist"
if command -v sha256sum >/dev/null 2>&1; then sha256sum "$file" > "$file.sha256"; else shasum -a 256 "$file" > "$file.sha256"; fi
ls -l "$file"
