#!/bin/bash
# Builds build/VoiceHub.app. "./build.sh dmg" also makes the disk image and its checksum.
# SIGN="Developer ID Application: ..." signs it for distribution; NOTARY=notarytool-profile also has Apple check it.
set -e
cd "$(dirname "$0")"
V=4.0.3; N=9; A=build/VoiceHub.app; R="$A/Contents/Resources"
BLOOD=$(command -v blood || echo "$HOME/.blood/bin/blood")
[ -x "$BLOOD" ] || { echo "Blood is missing: see https://blood-lang.org" >&2; exit 1; }
mkdir -p build; (cd src && "$BLOOD" build --release -o ../build/voicehub)
rm -rf "$A"; mkdir -p "$A/Contents/MacOS" "$R"
cp build/voicehub "$A/Contents/MacOS/VoiceHub"; cp icon.icns "$R/icona.icns"; cp -R resources/ "$R/"
mkdir -p "$R/en.lproj"
printf '"NSMicrophoneUsageDescription" = "VoiceHub listens only while you hold the key or record. The sound stays on this Mac.";\n' > "$R/en.lproj/InfoPlist.strings"
cat > "$A/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>VoiceHub</string>
<key>CFBundleDisplayName</key><string>VoiceHub</string>
<key>CFBundleIdentifier</key><string>tech.indexedai.voicehub</string>
<key>CFBundleExecutable</key><string>VoiceHub</string>
<key>CFBundleIconFile</key><string>icona</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$V</string>
<key>CFBundleVersion</key><string>$N</string>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleLocalizations</key><array><string>en</string></array>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>LSApplicationCategoryType</key><string>public.app-category.productivity</string>
<key>NSHighResolutionCapable</key><true/>
<key>NSMicrophoneUsageDescription</key><string>VoiceHub listens only while you hold the key or record. The sound stays on this Mac.</string>
</dict></plist>
P
cat > build/entitlements.plist <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>com.apple.security.device.audio-input</key><true/></dict></plist>
P
xattr -cr "$A"
if [ -n "$SIGN" ]; then codesign --force --options runtime --timestamp --entitlements build/entitlements.plist --sign "$SIGN" "$A"; else codesign --force --options runtime --entitlements build/entitlements.plist --sign - "$A" 2>/dev/null; fi
codesign --verify --strict "$A" && echo "ready: $A"
[ "$1" = dmg ] || exit 0
D=build; T=$(mktemp -d); cp -R "$A" "$T/VoiceHub.app"; ln -s /Applications "$T/Applications"
hdiutil create -quiet -ov -volname "VoiceHub $V" -srcfolder "$T" -format ULFO "$D/VoiceHub-$V.dmg"; rm -rf "$T"
if [ -n "$SIGN" ]; then codesign --timestamp --sign "$SIGN" "$D/VoiceHub-$V.dmg"; fi
if [ -n "$NOTARY" ]; then xcrun notarytool submit "$D/VoiceHub-$V.dmg" --keychain-profile "$NOTARY" --wait && xcrun stapler staple "$D/VoiceHub-$V.dmg"; fi
(cd $D; shasum -a 256 "VoiceHub-$V.dmg" | tee SHA256SUMS.txt)
