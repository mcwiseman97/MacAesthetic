#!/usr/bin/env python3
"""Snapshots the simulator device types installed with Xcode into Data/devices.json.
Mac Aesthetic reads the live list when Xcode is installed and falls back to this one when it isn't."""
import json, os, plistlib, re

ROOT = "/Library/Developer/CoreSimulator/Profiles/DeviceTypes"
out = []
for folder in sorted(os.listdir(ROOT)):
    if not folder.endswith(".simdevicetype"):
        continue
    res = f"{ROOT}/{folder}/Contents/Resources/"
    try:
        caps = plistlib.load(open(res + "capabilities.plist", "rb"))["capabilities"]
        screen = caps["ScreenDimensionsCapability"]
        w, h = screen["main-screen-width"], screen["main-screen-height"]
    except (OSError, KeyError):
        continue
    def whole(v):
        """A plist number as an Int the way the app reads it (NSNumber as? Int): whole numbers only."""
        return int(v) if isinstance(v, (int, float)) and not isinstance(v, bool) and float(v).is_integer() else None
    w, h = whole(w), whole(h)
    if w is None or h is None:
        continue
    main = next((d for d in caps.get("displays", []) if d.get("screenID") == 1), None)
    if main and (whole(main.get("width")) or 0) > 0 and (whole(main.get("height")) or 0) > 0:
        w, h = whole(main["width"]), whole(main["height"])
    try:
        profile = plistlib.load(open(res + "profile.plist", "rb"))
    except OSError:
        profile = {}
    name = folder[: -len(".simdevicetype")]
    family = ("iPhone" if name.startswith("iPhone") else "iPad" if name.startswith("iPad")
              else "Apple Watch" if "Watch" in name else "Apple TV" if "TV" in name
              else "Vision" if "Vision" in name else "Other")
    model = [int(n) for n in re.sub(r"^\D*", "", profile.get("modelIdentifier", "")).split(",") if n.isdigit()]
    out.append({"id": folder, "name": name, "family": family, "pixelWidth": w, "pixelHeight": h,
                "scale": whole(screen.get("main-screen-scale")) or 1,
                "cornerRadius": float(caps.get("DeviceCornerRadius", 0) or 0),
                "ppi": whole(screen.get("main-screen-pitch")) or 0, "model": model, "legacy": "maxRuntimeVersion" in profile})
json.dump(out, open(os.path.join(os.path.dirname(__file__), "..", "Data", "devices.json"), "w"), indent=1)
print(f"wrote Data/devices.json ({len(out)} devices)")
