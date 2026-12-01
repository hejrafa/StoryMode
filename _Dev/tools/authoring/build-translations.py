#!/usr/bin/env python3
# Turns a translation draft into a translations file for add-translations.py:
# { locale: { English text: translation } }. The draft (see README.md) gives
# each English text a letter and each NPC a placeholder; this fills in the
# NPCs' official names (.authoring-cache/names.json, from fetch-wowhead.py)
# and, in Korean, the particle each name needs after it.
#
#   python3 -I _Dev/tools/authoring/build-translations.py <draft.json> <translations.json>
#
# In the draft's texts, {Name} is the NPC's full name, {NameShort} its first
# part and {NameLast} its last (in Chinese the parts are split at the
# middle dot).
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import cache_file, load_json, save_json

if len(sys.argv) != 3:
    sys.exit("usage: build-translations.py <draft.json> <translations.json>")
draft_file, out_file = sys.argv[1:3]
draft = load_json(draft_file)
names = load_json(cache_file("names.json"), {})
if "_keys" not in draft:
    sys.exit(f"{draft_file}: no _keys (the letters' English texts)")
keys, npcs = draft["_keys"], draft.get("_npcs", {})

# Korean particles after a name depend on whether its last syllable ends in
# a consonant (batchim). Whichever form follows the placeholder in the
# draft, the one the name needs is written.
PARTICLES = [("이라는", "라는"), ("으로", "로"), ("이야", "야"), ("이", "가"), ("은", "는"), ("을", "를"), ("과", "와")]


def korean_particles(text, placeholder, name):
    last = name.rstrip()[-1:]
    if not ("가" <= last <= "힣"):
        return text
    final = (ord(last) - 0xAC00) % 28

    def fix(m):
        form = m.group(1)
        for consonant_form, vowel_form in PARTICLES:
            if form in (consonant_form, vowel_form):
                if consonant_form == "으로":
                    # ㄹ takes 로 too.
                    return placeholder + ("로" if final in (0, 8) else "으로")
                return placeholder + (consonant_form if final else vowel_form)
        return m.group(0)

    forms = sorted({f for pair in PARTICLES for f in pair}, key=len, reverse=True)
    return re.sub(re.escape(placeholder) + "(" + "|".join(forms) + r")(?=[\s,.!?·]|$)", fix, text)


def name_parts(name, locale):
    if locale in ("zhCN", "zhTW"):
        parts = re.split(r"[·‧]", name)
    else:
        parts = name.split(" ")
    return parts[0], parts[-1]


def official_name(npc_id, locale):
    entry = names.get(f"{locale}|npc|{npc_id}") or {}
    name = entry.get("name")
    if not name and locale == "esMX":
        # Wowhead often has Spain's Spanish only.
        name = (names.get(f"esES|npc|{npc_id}") or {}).get("name")
    return name or entry.get("english")


out = {}
for locale, texts in draft.items():
    if locale.startswith("_"):
        continue
    filled = {}
    for placeholder, npc_id in npcs.items():
        name = official_name(npc_id, locale)
        if not name:
            sys.exit(f"{locale}: no name for {{{placeholder}}} (npc {npc_id}); run fetch-wowhead.py npc:{npc_id}")
        filled[placeholder] = name
        filled[placeholder + "Short"], filled[placeholder + "Last"] = name_parts(name, locale)
    out[locale] = {}
    for letter, text in texts.items():
        for placeholder, name in filled.items():
            if locale == "koKR":
                text = korean_particles(text, "{" + placeholder + "}", name)
            text = text.replace("{" + placeholder + "}", name)
        left = re.findall(r"\{[A-Za-z]+\}", text)
        if left:
            sys.exit(f"{locale} {letter}: no NPC for {', '.join(left)} (add it to _npcs)")
        out[locale][keys[letter]] = text
    out[locale].update(draft.get("_names", {}).get(locale, {}))

save_json(out_file, out, indent=1)
print("locales", len(out))
