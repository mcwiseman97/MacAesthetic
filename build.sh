#!/bin/zsh
# Builds Mac Aesthetic and installs it to ~/Applications/Mac Aesthetic.app.
# Build products live in ~/Library/Developer/MacAesthetic, outside the repo
# (and outside Dropbox or iCloud, which would try to sync them).
#
# Usage: ./build.sh            release build, install
#        ./build.sh --debug    debug build, install
#        ./build.sh --open     install, then quit the running copy and open the new one
#        ./build.sh --share    install, then zip it with a read-me into dist/ to send to someone
#        ./build.sh --notarize sign with Developer ID, notarize with Apple and staple (use with --share)
#   NOTARY_PROFILE  notarytool keychain profile (default "notary"); see docs/Notarizing.md
set -euo pipefail
here=${0:A:h}
name="MacAesthetic"            # the executable and build folder
display="Mac Aesthetic"         # the app people see
scratch="$HOME/Library/Developer/$name/build"
config=release
[[ " $* " == *" --debug "* ]] && config=debug

# Sign with your Apple Development certificate when you have one (Xcode >
# Settings > Accounts). Otherwise sign ad hoc, which is fine for your own Mac.
# --notarize needs a Developer ID Application certificate instead.
notarize=0
[[ " $* " == *" --notarize "* ]] && notarize=1
profile="${NOTARY_PROFILE:-notary}"
identity="${SIGN_IDENTITY:-}"
if [[ -z "$identity" && $notarize == 1 ]]; then
  identity=$(security find-identity -v -p codesigning 2>/dev/null | grep -m1 -o '"Developer ID Application: [^"]*"' | tr -d '"' || true)
  [[ -n "$identity" ]] || { echo "--notarize needs a Developer ID Application certificate. See docs/Notarizing.md."; exit 1; }
  # Fail before the build, not after, when the notary profile is missing.
  xcrun notarytool history --keychain-profile "$profile" >/dev/null 2>&1 \
    || { echo "No notarytool profile named \"$profile\". See docs/Notarizing.md."; exit 1; }
fi
if [[ -z "$identity" ]]; then
  identity=$(security find-identity -v -p codesigning 2>/dev/null | grep -m1 -o '"Apple Development: [^"]*"' | tr -d '"' || true)
fi
[[ -n "$identity" ]] || identity=-

# Universal (Apple silicon and Intel), so a shared copy runs on any Mac with macOS 26.
swift build -c $config --arch arm64 --arch x86_64 --package-path "$here" --scratch-path "$scratch" 2>&1 | grep -E "error|warning|Build complete" | grep -v "^\[" || true
bin="$scratch/$config/$name"
[[ -x "$bin" ]] || { echo "build failed"; exit 1; }
# swift build can report success while an edited file failed to compile. Catch that.
stale=$(find "$here/Sources" -name '*.swift' -newer "$bin" | head -1)
if [[ -n "$stale" ]]; then
  echo "build failed: binary is older than $stale"
  swift build -c $config --package-path "$here" --scratch-path "$scratch" 2>&1 | grep -E "error" | head -20
  exit 1
fi

app="$HOME/Applications/$display.app"
mkdir -p "$HOME/Applications"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$bin" "$app/Contents/MacOS/$name"
sed -e "s/__BUILD__/$(date +%Y%m%d%H%M)/" "$here/Info.plist.in" > "$app/Contents/Info.plist"
# The icon: Icon/AppIcon.icon -> Resources/Assets.car + AppIcon.icns, rebuilt when it changed.
if [[ -d "$here/Icon/AppIcon.icon" ]]; then
  car="$here/Resources/Assets.car"
  if [[ ! -f "$car" || -n "$(find "$here/Icon/AppIcon.icon" -newer "$car" | head -1)" ]]; then
    "$here/tools/make_icon.sh"
  fi
  cp -X "$car" "$here/Resources/AppIcon.icns" "$app/Contents/Resources/"
fi
# Device sizes for the Devices page on Macs without Xcode (tools/make_devices.py refreshes it).
cp "$here/Data/devices.json" "$app/Contents/Resources/"
# Metal shaders for the Depth & Effects page, rebuilt when Effects.metal changes.
lib="$HOME/Library/Developer/$name/Effects.metallib"
if [[ ! -f "$lib" || "$here/Shaders/Effects.metal" -nt "$lib" ]]; then
  xcrun metal -target air64-apple-macos26.0 -c "$here/Shaders/Effects.metal" -o "${lib%.metallib}.air"
  xcrun metallib "${lib%.metallib}.air" -o "$lib"
fi
cp "$lib" "$app/Contents/Resources/"
xattr -cr "$app"
if [[ "$identity" == "Developer ID Application:"* ]]; then
  # Notarization requires the hardened runtime and a secure timestamp.
  codesign --force --options runtime --timestamp --sign "$identity" "$app" 2>&1 | grep -v "replacing existing signature" || true
else
  codesign --force --sign "$identity" "$app" 2>&1 | grep -v "replacing existing signature" || true
fi
codesign --verify --deep --strict "$app" || { echo "signature check failed"; exit 1; }
echo "installed $app (signed: ${identity})"

if [[ $notarize == 1 ]]; then
  work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
  ditto -c -k --keepParent "$app" "$work/upload.zip"
  echo "notarizing with Apple (usually a few minutes)…"
  xcrun notarytool submit "$work/upload.zip" --keychain-profile "$profile" --wait --output-format json > "$work/result.json" || true
  sub_id=$(plutil -extract id raw "$work/result.json" 2>/dev/null || true)
  sub_status=$(plutil -extract status raw "$work/result.json" 2>/dev/null || true)
  echo "notarization: ${sub_status:-no answer} ${sub_id}"
  if [[ "$sub_status" != "Accepted" ]]; then
    [[ -n "$sub_id" ]] && xcrun notarytool log "$sub_id" --keychain-profile "$profile"
    cat "$work/result.json"; exit 1
  fi
  xcrun stapler staple "$app"
  spctl --assess --type execute -vv "$app"
fi

if [[ " $* " == *" --open "* ]]; then
  osascript -e "quit app \"$display\"" 2>/dev/null || true
  sleep 0.5
  open "$app"
fi

if [[ " $* " == *" --share "* ]]; then
  # A zip made with ditto keeps the signature and the stapled ticket intact. Without --notarize
  # the person opening it confirms it once in System Settings; the read-me explains how.
  dist="$here/dist"
  rm -rf "$dist" && mkdir -p "$dist/$display"
  ditto "$app" "$dist/$display/$display.app"
  if [[ $notarize == 1 ]]; then
    # Notarized: drop the Open Anyway steps from the read-me.
    sed '/^2\. Open it\. The first time/,/^After that it opens normally\./c\
2. Open it.
' "$here/docs/Read Me.txt" > "$dist/$display/Read Me.txt"
  else
    cp "$here/docs/Read Me.txt" "$dist/$display/"
  fi
  cp "$here/LICENSE" "$dist/$display/LICENSE.txt"
  (cd "$dist" && ditto -c -k --sequesterRsrc --keepParent "$display" "$display.zip")
  rm -rf "$dist/$display"
  echo "shareable: $dist/$display.zip"
fi
