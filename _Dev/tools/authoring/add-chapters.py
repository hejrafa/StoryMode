#!/usr/bin/env python3
# Adds chapters, or quests to chapters a story has, from a spec (see
# README.md): each quest's line with its giver's map spot (Wowhead, from
# fetch-wowhead.py), the givers' portraits (the cmangos Classic database's
# models, .forever-scan-cache/cmangos.json) and chapter icons. Writes the
# story's data file, and <spec>.english.json, the new English strings that
# add-translations.py puts in every locale file.
#
#   python3 -I _Dev/tools/authoring/add-chapters.py <spec.json>
import os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import ROOT, SCAN_CACHE, cache_file, load_json, lua, save_json

if len(sys.argv) != 2:
    sys.exit(__doc__ or "usage: add-chapters.py <spec.json>")
spec_file = sys.argv[1]
spec = load_json(spec_file)
tips = load_json(cache_file("npc-spots.json"), {})
db = load_json(os.path.join(SCAN_CACHE, "cmangos.json"))

# Wowhead's tooltip zone (an AreaTable ID) -> Classic UiMap ID.
AREA_TO_UIMAP = {
    14: 1411, 215: 1412, 17: 1413, 36: 1416, 45: 1417, 3: 1418, 4: 1419, 85: 1420, 130: 1421, 28: 1422,
    139: 1423, 267: 1424, 47: 1425, 1: 1426, 51: 1427, 46: 1428, 12: 1429, 41: 1430, 10: 1431, 38: 1432,
    44: 1433, 33: 1434, 8: 1435, 40: 1436, 11: 1437, 141: 1438, 148: 1439, 331: 1440, 400: 1441, 406: 1442,
    405: 1443, 357: 1444, 15: 1445, 440: 1446, 16: 1447, 361: 1448, 490: 1449, 493: 1450, 1377: 1451,
    618: 1452, 1519: 1453, 1637: 1454, 1537: 1455, 1638: 1456, 1657: 1457, 1497: 1458,
}


def spot(npc_id):
    t = tips.get(str(npc_id)) or {}
    m = t.get("map") or {}
    ui = AREA_TO_UIMAP.get(m.get("zone"))
    coords = (m.get("coords") or {}).get("0") or []
    if not ui or not coords:
        return None
    x, y = coords[0]
    return ui, x / 100, y / 100

def model(npc_id):
    c = db["creatures"].get(str(npc_id)) or {}
    models = [m for m in c.get("models") or [] if m]
    return models[0] if models else None

path = os.path.join(ROOT, spec["file"])
with open(path, encoding="utf-8") as f:
    src = f.read()
english = []  # strings for enUS (and placeholders elsewhere)

def add_english(s):
    if s and s not in english:
        english.append(s)

# Portraits for every named giver.
displays = {}
for ch in spec["chapters"]:
    for q in ch["quests"]:
        if q.get("npcId") and q.get("npc"):
            m = model(q["npcId"])
            if m:
                displays[q["npc"]] = m

def quest_line(q):
    parts = [f'id = {q["id"]}']
    if q.get("altIds"):
        parts.append("altIds = { " + ", ".join(str(a) for a in q["altIds"]) + " }")
    parts.append(f'name = "{lua(q["name"])}"')
    add_english(q["name"])
    if q.get("npc"):
        parts.append(f'npc = "{lua(q["npc"])}"')
        add_english(q["npc"])
    if q.get("race"):
        r = q["race"]
        parts.append("race = " + (f'"{r}"' if isinstance(r, str) else "{ " + ", ".join(f'"{x}"' for x in r) + " }"))
    if q.get("excludeRace"):
        r = q["excludeRace"]
        parts.append("excludeRace = " + (f'"{r}"' if isinstance(r, str) else "{ " + ", ".join(f'"{x}"' for x in r) + " }"))
    if q.get("faction"):
        parts.append(f'faction = "{q["faction"]}"')
    if q.get("optional"):
        parts.append("optional = true")
    if q.get("instance"):
        parts.append(f'instance = "{q["instance"]}"')
    loc = spot(q["npcId"]) if q.get("npcId") else None
    if loc:
        parts.append(f"mapID = {loc[0]}, x = {loc[1]:.4f}, y = {loc[2]:.4f}")
    if q.get("place"):
        location = f'{q["npc"]}, {q["place"]}' if q.get("npc") and not q.get("placeOnly") else q["place"]
        parts.append(f'location = "{lua(location)}"')
        add_english(location)
    if q.get("gameVersions"):
        parts.append(f'gameVersions = {q["gameVersions"]}')
    return "                { " + ", ".join(parts) + " },"

# Quests added to a chapter the story has: at the start of its list, or
# after the line of a given quest.
for ch in [c for c in spec["chapters"] if c.get("extend")]:
    m = re.search(r'\n            chapter = "' + re.escape(ch["extend"]) + r'",', src)
    assert m, f"no chapter {ch['extend']}"
    qs = src.index("\n            quests = {\n", m.end()) + len("\n            quests = {\n")
    block = "\n".join(quest_line(q) for q in ch["quests"]) + "\n"
    if ch.get("afterQuest"):
        mm = re.compile(r"\n                \{ id = " + str(ch["afterQuest"]) + r",[^\n]*").search(src, qs - 1)
        assert mm, f"no quest {ch['afterQuest']}"
        src = src[:mm.end() + 1] + block + src[mm.end() + 1:]
    else:
        src = src[:qs] + block + src[qs:]
spec["chapters"] = [c for c in spec["chapters"] if not c.get("extend")] + [c for c in spec["chapters"] if c.get("extend")]

lines_by_chapter = []
for ch in [c for c in spec["chapters"] if not c.get("extend")]:
    out = ["        {"]
    for c in ch.get("comment", []):
        out.append(f"            -- {c}")
    out.append(f'            chapter = "{lua(ch["chapter"])}",')
    add_english(ch["chapter"])
    out.append(f'            requiredLevel = {ch["requiredLevel"]},')
    if ch.get("faction"):
        out.append(f'            faction = "{ch["faction"]}",')
    if ch.get("gameVersions"):
        out.append(f'            gameVersions = {ch["gameVersions"]},')
    for field in ("summary", "summaryAlliance", "summaryHorde", "recap", "recapAlliance", "recapHorde"):
        if ch.get(field):
            out.append(f'            {field} = "{lua(ch[field])}",')
            add_english(ch[field])
    out.append("            quests = {")
    for q in ch["quests"]:
        out.append(quest_line(q))
    out.append("            },")
    out.append("        },")
    lines_by_chapter.append((ch, "\n".join(out)))

# Insert each chapter after the named one, or at the end.
for ch, block in lines_by_chapter:
    after = ch.get("after")
    if ch.get("before"):
        m = re.search(r'\n        \{\n(?:            --[^\n]*\n)*            chapter = "' + re.escape(ch["before"]) + r'",', src)
        assert m, f"no chapter {ch['before']}"
        src = src[:m.start() + 1] + block + "\n" + src[m.start() + 1:]
    elif after:
        m = re.search(r'\n        \{\n(?:            --[^\n]*\n)*            chapter = "' + re.escape(after) + r'",', src)
        assert m, f"no chapter {after}"
        end = src.index("\n        },\n", m.end()) + len("\n        },\n")
        src = src[:end] + block + "\n" + src[end:]
    else:
        end = src.rindex("\n    },\n}")
        src = src[:end] + "\n" + block + src[end:]

# Portraits.
m = re.search(r"\n    npcDisplayIDs = \{\n", src)
if not m:
    at = src.index("\n    chapters = {\n")
    src = src[:at] + "\n    npcDisplayIDs = {\n    }," + "\n" + src[at:]
    m = re.search(r"\n    npcDisplayIDs = \{\n", src)
close = src.index("\n    },", m.end())
existing = src[m.end():close]
new = [f'        ["{lua(n)}"] = {d},' for n, d in displays.items() if f'["{n}"]' not in existing]
if new:
    src = src[:close] + "\n        -- Added givers' models from the cmangos Classic database.\n" + "\n".join(new) + src[close:]

# Chapter icons.
for ch in spec["chapters"]:
    if ch.get("icon") is not None:
        m = re.search(r"\n    chapterIcons = \{\n", src)
        close = src.index("\n    },", m.end())
        icon = ch["icon"] if isinstance(ch["icon"], int) else f'"{lua(ch["icon"])}"'
        src = src[:close] + f'\n        ["{lua(ch["chapter"])}"] = {icon},' + (f"  -- {ch['iconNote']}" if ch.get("iconNote") else "") + src[close:]

with open(path, "w", encoding="utf-8") as f:
    f.write(src)
save_json(re.sub(r"\.json$", "", spec_file) + ".english.json", english, indent=1)
missing = [q["npc"] for ch in spec["chapters"] for q in ch["quests"] if q.get("npcId") and not spot(q["npcId"])]
print("chapters", len(spec["chapters"]), "strings", len(english), "no spot for:", sorted(set(missing)))
