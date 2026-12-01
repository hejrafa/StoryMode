#!/usr/bin/env python3
# Quests from the cmangos Classic database dump (cmangos/classic-db's
# ClassicDB_*.sql.gz, as forever-quest-scan.mjs --cmangos takes): their
# texts, levels, class and race masks and chain links, the material for a
# chapter's spec and its journal entry, and what each asks for, with the
# items, creatures and objects named. Prints those as kind:id terms for
# fetch-wowhead.py, whose official names a recap can use.
#
#   python3 -I _Dev/tools/authoring/cmangos-extract.py <dump.sql.gz> <out.json> <questID | file>...
#
# A file gives the first number of each of its lines.
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import dump_rows, save_json

if len(sys.argv) < 4:
    sys.exit("usage: cmangos-extract.py <dump.sql.gz> <out.json> <questID | file>...")
dump, out_file = sys.argv[1:3]
wanted = set()
for arg in sys.argv[3:]:
    if arg.isdigit():
        wanted.add(int(arg))
    else:
        with open(arg, encoding="utf-8") as f:
            wanted |= {int(m.group(1)) for m in re.finditer(r"^\s*(\d+)", f.read(), re.M)}

KEEP = [
    "entry", "Title", "Details", "Objectives", "OfferRewardText", "RequestItemsText", "EndText",
    "MinLevel", "QuestLevel", "RequiredClasses", "RequiredRaces",
    "PrevQuestId", "NextQuestId", "NextQuestInChain", "ExclusiveGroup",
    "RewChoiceItemId1", "RewChoiceItemId2", "RewChoiceItemId3", "RewItemId1", "RewSpell", "RewSpellCast",
]
TEMPLATES = {"creature_template": "npc", "item_template": "item", "gameobject_template": "object"}

quests, needs, template_names = {}, {}, {}
for table, row in dump_rows(dump, {"quest_template", *TEMPLATES}):
    # The ID is each table's first column (entry, or Entry for creatures).
    oid = int(next(iter(row.values())))
    if table == "quest_template":
        quest = oid
        if quest not in wanted:
            continue
        quests[quest] = {k: row[k] for k in KEEP if k in row}
        asks = []
        for column, value in row.items():
            if value in ("0", "") or not re.match(r"(ReqItemId|ReqSourceId|SrcItemId|ReqCreatureOrGOId)\d*$", column):
                continue
            number = int(value)
            if column.startswith("ReqCreatureOrGOId"):
                # A negative ID is a game object's.
                asks.append(("npc", number) if number > 0 else ("object", -number))
            else:
                asks.append(("item", number))
        needs[quest] = list(dict.fromkeys(asks))
    else:
        template_names[(TEMPLATES[table], oid)] = row.get("Name") or row.get("name")

terms = []
for quest, asks in needs.items():
    quests[quest]["needs"] = [f"{kind}:{oid} {template_names.get((kind, oid)) or '?'}" for kind, oid in asks]
    terms += [f"{kind}:{oid}" for kind, oid in asks]

save_json(out_file, {str(q): quests[q] for q in sorted(quests)}, indent=1)
print("found", len(quests), "of", len(wanted), "quests")
missing = sorted(wanted - set(quests))
if missing:
    print("not in the dump:", " ".join(map(str, missing)))
if terms:
    print("terms:", " ".join(dict.fromkeys(terms)))
