#!/usr/bin/env python3
"""Compare the strings Xcode extracted during the build with the catalog.

Usage: python3 Scripts/check_strings.py <derivedDataPath>

Xcode writes every localizable key it finds (Text("…"), String(localized:),
Button titles, …) to *.stringsdata files. Any key missing from
SharedCore/Resources/Localizable.xcstrings, or present without a Spanish
translation, would show up in English on a Spanish iPhone, so it is listed
here and the step fails.
"""
import json
import pathlib
import sys

root = pathlib.Path(__file__).resolve().parent.parent
build = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "build")
if not build.is_absolute():
    build = root / build
catalog = json.loads((root / "SharedCore/Resources/Localizable.xcstrings").read_text())
entries = catalog["strings"]

extracted = {}
for path in build.rglob("*.stringsdata"):
    try:
        data = json.loads(path.read_text())
    except Exception:
        continue
    for table, items in data.get("tables", {}).items():
        if table != "Localizable":
            continue
        for item in items:
            extracted.setdefault(item["key"], set()).add(path.name.split(".")[0])

missing = sorted(k for k in extracted if k not in entries)
untranslated = sorted(
    k for k in extracted
    if k in entries
    and entries[k].get("shouldTranslate", True)
    and "es" not in entries[k].get("localizations", {})
)

print(f"{len(extracted)} keys extracted, {len(entries)} in catalog")
for key in missing:
    print(f"MISSING  {key!r}   (from {', '.join(sorted(extracted[key]))})")
for key in untranslated:
    print(f"NO-ES    {key!r}")
for key in missing[:10]:
    print(f"::warning::Missing from Localizable.xcstrings: {key}")
sys.exit(1 if (missing or untranslated) else 0)
