#!/usr/bin/env python3
"""Apply platform metadata required by the mobile photo picker after flutter create."""
from pathlib import Path
import plistlib

info_plist = Path("ios/Runner/Info.plist")
if not info_plist.is_file():
    raise SystemExit(f"Expected generated iOS plist at {info_plist}; run flutter create first.")

with info_plist.open("rb") as source:
    settings = plistlib.load(source)

settings["NSPhotoLibraryUsageDescription"] = (
    "برای افزودن عکس‌های انتخابی شما به پرونده ملک، دسترسی به گالری لازم است."
)

with info_plist.open("wb") as target:
    plistlib.dump(settings, target, sort_keys=False)

print("Configured iOS photo-library usage description.")
