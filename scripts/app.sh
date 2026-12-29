#!/bin/sh
# Builds Glyphemia.app with the icon library inside, signs it ad hoc, and zips it into dist.
# usage: scripts/app.sh [folder for the unzipped app]
set -eu
cd "$(dirname "$0")/.."
export PATH="$HOME/.blood/bin:$PATH"
version=$(sed -n 's/^ *version: "\(.*\)"$/\1/p' studio/package.blood)
# Synced folders add attributes that codesign refuses, so the app is put together elsewhere.
out=${1:-$(mktemp -d)}
app=$out/Glyphemia.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
blood build glyphemia.studio.main --opt 1 --lto thin -o "$app/Contents/MacOS/glyphemia-studio"
blood build glyphemia.cli.main --opt 1 --lto thin -o "$app/Contents/MacOS/glyphemia"
cp -R library "$app/Contents/Resources/library"
cp brand/Glyphemia.icns LICENSE "$app/Contents/Resources/"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>glyphemia-studio</string>
  <key>CFBundleIdentifier</key><string>com.github.abaans.glyphemia</string>
  <key>CFBundleName</key><string>Glyphemia</string>
  <key>CFBundleDisplayName</key><string>Glyphemia</string>
  <key>CFBundleIconFile</key><string>Glyphemia</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>CFBundleVersion</key><string>$version</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.graphics-design</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict></plist>
PLIST
xattr -cr "$app"
codesign --force --sign - "$app/Contents/MacOS/glyphemia"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
zip=dist/Glyphemia-$version-macos-$(uname -m).zip
mkdir -p dist
rm -f "$zip"
ditto -c -k --norsrc --noextattr --keepParent "$app" "$zip"
echo "$zip $(du -h "$zip" | cut -f1)"
echo "$app $(du -sh "$app" | cut -f1)"
