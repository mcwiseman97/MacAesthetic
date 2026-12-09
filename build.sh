#!/bin/zsh
# Builds Mac Aesthetic and installs it to ~/Applications/Mac Aesthetic.app.
# Build products live in ~/Library/Developer/MacAesthetic, outside the repo
# (and outside Dropbox or iCloud, which would try to sync them).
#
# Usage: ./build.sh            release build, install
#        ./build.sh --debug    debug build, install
#        ./build.sh --open     install, then quit the running copy and open the new one
#        ./build.sh --share    install, then zip it with a read-me into dist/ to send to someone
#        ./build.sh --dmg      install, then make a drag-to-Applications disk image in dist/
#        ./build.sh --notarize sign with Developer ID, notarize with Apple and staple (use with --share or --dmg)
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
# The license travels inside the app, so every copy carries it (the DMG shows only the app).
cp "$here/LICENSE" "$app/Contents/Resources/LICENSE.txt"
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

# Sends a zip or DMG to Apple's notary service and stops the build if Apple rejects it.
notarize_upload() {
  local file=$1 result="$work/result.json"
  xcrun notarytool submit "$file" --keychain-profile "$profile" --wait --output-format json > "$result" || true
  local sub_id=$(plutil -extract id raw "$result" 2>/dev/null || true)
  local sub_status=$(plutil -extract status raw "$result" 2>/dev/null || true)
  echo "notarization: ${sub_status:-no answer} ${sub_id}"
  if [[ "$sub_status" != "Accepted" ]]; then
    [[ -n "$sub_id" ]] && xcrun notarytool log "$sub_id" --keychain-profile "$profile"
    cat "$result"; exit 1
  fi
}
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT

if [[ $notarize == 1 ]]; then
  ditto -c -k --keepParent "$app" "$work/upload.zip"
  echo "notarizing the app with Apple (usually a few minutes)…"
  notarize_upload "$work/upload.zip"
  xcrun stapler staple "$app"
  spctl --assess --type execute -vv "$app"
fi

if [[ " $* " == *" --open "* ]]; then
  osascript -e "quit app \"$display\"" 2>/dev/null || true
  sleep 0.5
  open "$app"
fi

share=0; dmg=0
[[ " $* " == *" --share "* ]] && share=1
[[ " $* " == *" --dmg "* ]] && dmg=1
if [[ $share == 1 || $dmg == 1 ]]; then
  # The app with its read-me and license, as the person receiving it sees them.
  dist="$here/dist"
  stage="$work/$display"
  rm -rf "$dist" && mkdir -p "$dist" "$stage"
  ditto "$app" "$stage/$display.app"
  if [[ $notarize == 1 ]]; then
    # Notarized: drop the Open Anyway steps from the read-me.
    sed '/^2\. Open it\. The first time/,/^After that it opens normally\./c\
2. Open it.
' "$here/docs/Read Me.txt" > "$stage/Read Me.txt"
  else
    cp "$here/docs/Read Me.txt" "$stage/"
  fi
  cp "$here/LICENSE" "$stage/LICENSE.txt"
fi

if [[ $share == 1 ]]; then
  # A zip made with ditto keeps the signature and the stapled ticket intact. Without --notarize
  # the person opening it confirms it once in System Settings; the read-me explains how.
  (cd "$work" && ditto -c -k --sequesterRsrc --keepParent "$display" "$dist/$display.zip")
  echo "shareable: $dist/$display.zip"
fi

if [[ $dmg == 1 ]]; then
  # A styled installer window: the app and an Applications shortcut over a background that
  # points from one to the other. Icon positions here must match tools/make_dmg_background.swift.
  # hdiutil still works on macOS 27 but warns on every call that diskutil image replaces it.
  hdiutil() { command hdiutil "$@" 2> >(grep -v "is deprecated" >&2); }
  art="$HOME/Library/Developer/$name/dmg"
  mkdir -p "$art"
  if [[ ! -f "$art/background.tiff" || "$here/tools/make_dmg_background.swift" -nt "$art/background.tiff" ]]; then
    swift "$here/tools/make_dmg_background.swift" "$art" >/dev/null
    # One TIFF holding the 1x and 2x art, so Finder draws the sharp one on Retina screens.
    tiffutil -cathidpicheck "$art/background.png" "$art/background@2x.png" -out "$art/background.tiff" >/dev/null 2>&1
  fi
  vol="$work/volume"
  mkdir -p "$vol/.background"
  ditto "$stage/$display.app" "$vol/$display.app"
  ln -s /Applications "$vol/Applications"
  cp "$art/background.tiff" "$vol/.background/background.tiff"

  # Finder saves the window layout in the volume's .DS_Store, so start with a writable image.
  rw="$work/writable.dmg"
  mb=$(( $(du -sm "$vol" | cut -f1) + 20 ))
  hdiutil create -volname "$display" -srcfolder "$vol" -fs HFS+ -format UDRW -size ${mb}m -ov "$rw" >/dev/null
  attach=$(hdiutil attach "$rw" -readwrite -noverify -noautoopen)
  device=$(print -r -- "$attach" | awk '/Apple_HFS/ {print $1}')
  mount=$(print -r -- "$attach" | awk -F'\t' '/Apple_HFS/ {print $NF}')
  disk=${mount:t}
  # Window: 660 x 400 content, no toolbar, status bar or path bar, 128 pt icons, no arrangement.
  # The bounds add 28 pt for the title bar.
  osascript <<APPLESCRIPT >/dev/null
tell application "Finder"
  tell disk "$disk"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set pathbar visible of container window to false
    set bounds of container window to {200, 120, 860, 548}
    set opts to icon view options of container window
    set arrangement of opts to not arranged
    set icon size of opts to 128
    set text size of opts to 13
    set label position of opts to bottom
    set shows item info of opts to false
    set shows icon preview of opts to true
    set background picture of opts to file ".background:background.tiff"
    set position of item "$display.app" of container window to {180, 180}
    set position of item "Applications" of container window to {480, 180}
    update without registering applications
    delay 1
    close
  end tell
end tell
APPLESCRIPT
  # Wait for Finder to write the layout, then seal the image.
  for _ in {1..20}; do [[ -f "$mount/.DS_Store" ]] && break; sleep 0.5; done
  [[ -f "$mount/.DS_Store" ]] || { echo "Finder did not save the window layout"; hdiutil detach "$device" -quiet; exit 1; }
  # The disk's own icon. It goes in last: hdiutil leaves .VolumeIcon.icns out of -srcfolder,
  # and Finder deletes it while saving the window layout.
  cp "$here/Resources/AppIcon.icns" "$mount/.VolumeIcon.icns"
  SetFile -a C "$mount"
  rm -rf "$mount/.fseventsd" "$mount/.Trashes"
  chmod -Rf go-w "$mount" 2>/dev/null || true
  sync
  hdiutil detach "$device" -quiet || { sleep 2; hdiutil detach "$device" -force -quiet; }

  # Compress to a read-only image. ULMO (LZMA) opens on macOS 10.15 and later.
  image="$dist/$display.dmg"
  hdiutil convert "$rw" -format ULMO -ov -o "$image" >/dev/null
  if [[ "$identity" != "-" ]]; then
    codesign --force --timestamp --sign "$identity" "$image"
  fi
  if [[ $notarize == 1 ]]; then
    # The app inside is already stapled; the image gets its own ticket so Gatekeeper trusts it offline too.
    echo "notarizing the disk image with Apple…"
    notarize_upload "$image"
    xcrun stapler staple "$image"
    spctl --assess --type open --context context:primary-signature -vv "$image"
  fi
  echo "disk image: $image"
fi
