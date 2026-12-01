#!/usr/bin/env python3
# Fetches from Wowhead's tooltip server what the other authoring tools need,
# into .authoring-cache:
#   names.json      official names in every client language: the specs'
#                   quests and givers, and any kind:id named (an item, npc
#                   or object a recap mentions, as cmangos-extract.py lists
#                   them), with its English name. Classic data; Italian from
#                   Retail, which has it for what Retail kept. A name Wowhead
#                   lacks is kept as null and translated by hand.
#   npc-spots.json  where each spec giver stands (add-chapters.py's map pins)
# Only what the cache lacks is fetched, a request a second.
#
#   python3 -I _Dev/tools/authoring/fetch-wowhead.py [spec.json]... [item:7206 npc:9619 object:...]...
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import LOCALES, FetchFailed, cache_file, load_json, save_json, wowhead_name, wowhead_npc_spot

args = sys.argv[1:]
if not args:
    sys.exit("usage: fetch-wowhead.py [spec.json]... [kind:id]...")

names_file, spots_file = cache_file("names.json"), cache_file("npc-spots.json")
names = load_json(names_file, {})
spots = load_json(spots_file, {})

# (kind, id) -> its English name, or None for a term (asked of Wowhead too).
wanted, givers = {}, []
for arg in args:
    if arg.endswith(".json"):
        for ch in load_json(arg)["chapters"]:
            for q in ch["quests"]:
                wanted[("quest", q["id"])] = q["name"]
                if q.get("npc") and q.get("npcId"):
                    wanted[("npc", q["npcId"])] = q["npc"]
                    givers.append(q["npcId"])
    else:
        kind, _, oid = arg.partition(":")
        if kind not in ("quest", "npc", "item", "object") or not oid.isdigit():
            sys.exit(f"not a spec or kind:id: {arg}")
        wanted.setdefault((kind, int(oid)), None)

fetched, failed = 0, []
try:
    for (kind, oid), english in wanted.items():
        if english is None:
            key = f"enUS|{kind}|{oid}"
            if key not in names:
                try:
                    english = wowhead_name(kind, oid, "enUS")
                except FetchFailed as e:
                    failed.append(str(e))
                    continue
                names[key] = {"english": english, "name": english}
                fetched += 1
            english = names[key]["english"]
        for locale in LOCALES[1:]:
            key = f"{locale}|{kind}|{oid}"
            if key in names:
                continue
            try:
                names[key] = {"english": english, "name": wowhead_name(kind, oid, locale)}
            except FetchFailed as e:
                failed.append(str(e))
                continue
            fetched += 1
            if fetched % 25 == 0:
                save_json(names_file, names)
    for npc_id in dict.fromkeys(givers):
        if str(npc_id) in spots:
            continue
        try:
            spots[str(npc_id)] = wowhead_npc_spot(npc_id)
        except FetchFailed as e:
            failed.append(str(e))
            continue
        fetched += 1
finally:
    save_json(names_file, names)
    save_json(spots_file, spots)

print("fetched", fetched, "| names cached", len(names), "| givers' spots cached", len(spots))
for f in failed:
    print("FAILED", f)
sys.exit(1 if failed else 0)
