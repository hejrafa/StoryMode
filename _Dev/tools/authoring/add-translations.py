#!/usr/bin/env python3
# Writes a spec's new strings (<spec>.english.json, from add-chapters.py)
# into every locale file, before "-- END CONTENT STRINGS". Each comes from,
# in order: the translations file (build-translations.py), the official
# quest or NPC name (.authoring-cache/names.json), or for an "NPC, Place"
# line, the translated NPC and place (.authoring-cache/places.json, from
# place-names.py). Strings a locale file already has are left alone, and
# whatever has no translation is listed as a PROBLEM to translate by hand.
#
#   python3 -I _Dev/tools/authoring/add-translations.py <spec.json> <translations.json>
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import LOCALES, ROOT, cache_file, load_json, lua, read_locale

if len(sys.argv) != 3:
    sys.exit("usage: add-translations.py <spec.json> <translations.json>")
spec_file, translations_file = sys.argv[1:3]
spec = load_json(spec_file)
english = load_json(re.sub(r"\.json$", "", spec_file) + ".english.json")
names = load_json(cache_file("names.json"), {})
places = load_json(cache_file("places.json"), {})
translations = load_json(translations_file)

quest_ids, npc_ids, locations = {}, {}, {}
for ch in spec["chapters"]:
    for q in ch["quests"]:
        quest_ids.setdefault(q["name"], q["id"])
        if q.get("npc") and q.get("npcId"):
            npc_ids.setdefault(q["npc"], q["npcId"])
        if q.get("place") and q.get("npc") and not q.get("placeOnly"):
            locations[f'{q["npc"]}, {q["place"]}'] = (q["npc"], q["place"])

problems = []
for locale in LOCALES:
    path = os.path.join(ROOT, "Locales", f"{locale}.lua")
    src, have = read_locale(path)
    extra = translations.get(locale, {}) if locale != "enUS" else {}
    added = {}

    def name_of(s):
        return added.get(s) or have.get(s) or extra.get(s)

    def official(kind, oid):
        return (names.get(f"{locale}|{kind}|{oid}") or {}).get("name")

    def place_of(place):
        # Italian has no Classic area names (the client's are English).
        if name_of(place):
            return name_of(place)
        if locale != "itIT" and (places.get(place) or {}).get(locale):
            return re.sub(r"\s*\([^)]*\)$", "", places[place][locale])
        return None

    out = []
    for s in english:
        if s in have:
            continue
        if locale == "enUS":
            value = s
        elif s in extra:
            value = extra[s]
        elif s in quest_ids and official("quest", quest_ids[s]):
            value = official("quest", quest_ids[s])
        elif s in npc_ids and official("npc", npc_ids[s]):
            value = official("npc", npc_ids[s])
        elif s in locations:
            npc, place = locations[s]
            npc_name = name_of(npc) or official("npc", npc_ids.get(npc))
            place_name = place_of(place)
            if not (npc_name and place_name):
                problems.append(f"{locale}: no translation for location {s!r} (npc {npc_name!r}, place {place_name!r})")
                continue
            value = npc_name + ("，" if locale in ("zhCN", "zhTW") else ", ") + place_name
        else:
            problems.append(f"{locale}: no translation for {s[:60]!r}")
            continue
        added[s] = value
        out.append(f'L["{lua(s)}"] = "{lua(value)}"')
    if out:
        marker = "-- END CONTENT STRINGS"
        if marker not in src:
            sys.exit(f"{path}: no {marker} line")
        src = src.replace(marker, "\n".join(out) + "\n" + marker, 1)
        with open(path, "w", encoding="utf-8") as f:
            f.write(src)
    print(locale, len(out), "strings")
for p in problems:
    print("PROBLEM", p)
