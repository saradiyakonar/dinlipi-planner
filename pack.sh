#!/bin/zsh
# Builds "Dinlipi Swift.app" into release/. Needs only Apple's command line tools, not Xcode: mac/pack.sh
set -euo pipefail
cd "${0:A:h}"
SDKS=/Library/Developer/CommandLineTools/SDKs
[[ -z "${SDKROOT:-}" && -d $SDKS/MacOSX26.5.sdk ]] && export SDKROOT=$SDKS/MacOSX26.5.sdk
python3 tests/twins.py
swift build -c release --product Dinlipi
version=$(<VERSION)
stage=$(mktemp -d); app="$stage/Dinlipi Swift.app"; trap 'rm -rf "$stage"' EXIT
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$(swift build -c release --show-bin-path)/Dinlipi" "$app/Contents/MacOS/Dinlipi"
strip -x "$app/Contents/MacOS/Dinlipi"
cp -R Fonts "$app/Contents/Resources/Fonts"
cp icon/icon.icns "$app/Contents/Resources/icon.icns"
why='To show your Google calendars next to your plans, and add events to them when you ask.'
cat > "$app/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Dinlipi</string>
<key>CFBundleIdentifier</key><string>app.dinlipi.swift</string>
<key>CFBundleName</key><string>Dinlipi Swift</string>
<key>CFBundleDisplayName</key><string>Dinlipi Swift</string>
<key>CFBundleIconFile</key><string>icon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>$version</string>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>LSApplicationCategoryType</key><string>public.app-category.productivity</string>
<key>NSHighResolutionCapable</key><true/>
<key>NSPrincipalClass</key><string>NSApplication</string>
<key>NSCalendarsFullAccessUsageDescription</key><string>$why</string>
<key>NSCalendarsUsageDescription</key><string>$why</string>
</dict></plist>
P
plutil -lint -s "$app/Contents/Info.plist"
# The Mac remembers a permission by what the app says it is. Left alone that's a fingerprint of this exact build, so every update lost the calendars.
codesign --force --deep --sign - -r='designated => identifier "app.dinlipi.swift"' "$app"
codesign --verify --deep --strict "$app"
mkdir -p release; out="$PWD/release/Dinlipi Swift.app"
rm -rf "$out"; mv "$app" "$out"; echo "$out"
