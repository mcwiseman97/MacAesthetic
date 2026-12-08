#!/bin/zsh
# Builds Mac Aesthetic and installs it to ~/Applications/Mac Aesthetic.app.
# Build products live in ~/Library/Developer/MacAesthetic, outside the repo
# (and outside Dropbox or iCloud, which would try to sync them).
#
# Usage: ./build.sh            release build, install
#        ./build.sh --debug    debug build, install
#        ./build.sh --open     install, then quit the running copy and open the new one
#        ./build.sh --share    install, then zip it with a read-me into dist/ to send to someone
set -euo pipefail
here=${0:A:h}
name="MacAesthetic"            # the executable and build folder
display="Mac Aesthetic"         # the app people see
scratch="$HOME/Library/Developer/$name/build"
config=release
[[ " $* " == *" --debug "* ]] && config=debug

# Sign with your Apple Development certificate when you have one (Xcode >
# Settings > Accounts). Otherwise sign ad hoc, which is fine for your own Mac.
identity="${SIGN_IDENTITY:-}"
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
xattr -cr "$app"
codesign --force --sign "$identity" "$app" 2>&1 | grep -v "replacing existing signature" || true
echo "installed $app (signed: ${identity})"

if [[ " $* " == *" --open "* ]]; then
  osascript -e "quit app \"$display\"" 2>/dev/null || true
  sleep 0.5
  open "$app"
fi

if [[ " $* " == *" --share "* ]]; then
  # A zip made with ditto keeps the signature intact. Without a Developer ID and notarization,
  # the person opening it confirms it once in System Settings; the read-me explains how.
  dist="$here/dist"
  rm -rf "$dist" && mkdir -p "$dist/$display"
  ditto "$app" "$dist/$display/$display.app"
  cp "$here/docs/Read Me.txt" "$dist/$display/"
  (cd "$dist" && ditto -c -k --sequesterRsrc --keepParent "$display" "$display.zip")
  rm -rf "$dist/$display"
  echo "shareable: $dist/$display.zip"
fi
