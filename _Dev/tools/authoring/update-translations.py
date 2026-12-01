#!/usr/bin/env python3
# Rewrites the strings a translations file corrects: for each locale, every
# key the locale file already has whose value differs. Keys it lacks are
# left for add-translations.py.
#
#   python3 -I _Dev/tools/authoring/update-translations.py <translations.json>
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import ROOT, load_json, lua

if len(sys.argv) != 2:
    sys.exit("usage: update-translations.py <translations.json>")
translations = load_json(sys.argv[1])
for locale, table in translations.items():
    path = os.path.join(ROOT, "Locales", f"{locale}.lua")
    with open(path, encoding="utf-8") as f:
        src = f.read()
    changed = 0
    for english, value in table.items():
        m = re.search(r'^L\["' + re.escape(lua(english)) + r'"\] = "((?:[^"\\]|\\.)*)"$', src, re.M)
        if m and m.group(1) != lua(value):
            src = src[:m.start(1)] + lua(value) + src[m.end(1):]
            changed += 1
    if changed:
        with open(path, "w", encoding="utf-8") as f:
            f.write(src)
    print(locale, changed, "updated")
