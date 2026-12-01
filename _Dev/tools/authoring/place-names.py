#!/usr/bin/env python3
# Looks up places (zones, towns, caves) by their English name in WoW
# Forever's AreaTable in every client language, and keeps them in
# .authoring-cache/places.json for add-translations.py's "NPC, Place"
# lines. The tables come from wago.tools into .forever-scan-cache, named as
# _Dev/tools/wago-tables.mjs names them for the Node tools, which share
# them; the build is the cached English table's unless --build names
# another.
#
#   python3 -I _Dev/tools/authoring/place-names.py [--build 1.60.1.70938] <place>...
import csv
import glob
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import LOCALES, SCAN_CACHE, cache_file, download, load_json, save_json

args = sys.argv[1:]
build = None
if "--build" in args:
    at = args.index("--build")
    build = args[at + 1]
    del args[at:at + 2]
if not args:
    sys.exit("usage: place-names.py [--build <build>] <place>...")
if not build:
    found = sorted(glob.glob(os.path.join(SCAN_CACHE, "AreaTable-*.csv")))
    builds = [m.group(1) for f in found if (m := re.search(r"AreaTable-([\d.]+)\.csv$", f))]
    if not builds:
        sys.exit("No AreaTable in .forever-scan-cache: pass --build with WoW Forever's build.")
    build = builds[-1]


def area_names(locale):
    suffix = "" if locale == "enUS" else f"-{locale}"
    path = os.path.join(SCAN_CACHE, f"AreaTable-{build}{suffix}.csv")
    url = f"https://wago.tools/db2/AreaTable/csv?build={build}" + ("" if locale == "enUS" else f"&locale={locale}")
    download(url, path)
    with open(path, encoding="utf-8", newline="") as f:
        return {row["ID"]: row["AreaName_lang"] for row in csv.DictReader(f)}


english = area_names("enUS")
tables = {locale: area_names(locale) for locale in LOCALES[1:]}
places_file = cache_file("places.json")
places = load_json(places_file, {})
missing = []
for place in args:
    ids = [area_id for area_id, name in english.items() if name == place]
    if not ids:
        missing.append(place)
        continue
    places[place] = {locale: tables[locale].get(ids[0]) for locale in LOCALES[1:]}
    print(place, "|", " | ".join(f"{locale}: {name}" for locale, name in places[place].items()))
save_json(places_file, places, indent=1)
for place in missing:
    print("NOT FOUND", place)
sys.exit(1 if missing else 0)
