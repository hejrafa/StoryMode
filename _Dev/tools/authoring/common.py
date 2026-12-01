"""Shared by the chapter-authoring tools: where the addon and the caches are,
the client languages, Lua strings, Wowhead's tooltip server and the cmangos
Classic database dump. Standard library only."""

import gzip
import json
import os
import re
import time
import urllib.error
import urllib.request

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."))
# What the authoring tools fetch (names, places, givers' spots), kept between
# runs and out of git.
CACHE = os.path.join(ROOT, ".authoring-cache")
# Kept by the forever-* tools: cmangos.json, the wago.tools tables.
SCAN_CACHE = os.path.join(ROOT, ".forever-scan-cache")

# The client languages but English, with Wowhead's number for each.
WOWHEAD_LOCALES = {
    "deDE": 3, "esES": 6, "esMX": 11, "frFR": 2, "itIT": 9,
    "koKR": 1, "ptBR": 8, "ruRU": 7, "zhCN": 4, "zhTW": 10,
}
LOCALES = ["enUS", *WOWHEAD_LOCALES]


def cache_file(name):
    os.makedirs(CACHE, exist_ok=True)
    return os.path.join(CACHE, name)


def load_json(path, default=None):
    if default is not None and not os.path.exists(path):
        return default
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def save_json(path, data, indent=None):
    """Written whole or not at all, so an interrupted fetch keeps the cache."""
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=indent)
    os.replace(tmp, path)


def lua(s):
    """A string as it goes between double quotes in a Lua file."""
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def unlua(s):
    return re.sub(r"\\(.)", lambda m: {"n": "\n"}.get(m.group(1), m.group(1)), s)


def read_locale(path):
    """A locale file's L["key"] = "value" lines, unescaped."""
    with open(path, encoding="utf-8") as f:
        src = f.read()
    pattern = r'^L\["((?:[^"\\]|\\.)*)"\] = "((?:[^"\\]|\\.)*)"'
    return src, {unlua(m.group(1)): unlua(m.group(2)) for m in re.finditer(pattern, src, re.M)}


# ── Wowhead ──────────────────────────────────────────────────────────────
# One request a second: the tooltip server is shared, and nothing here is
# in a hurry.
WOWHEAD_DELAY = 1.0


class FetchFailed(Exception):
    pass


def wowhead_tooltip(url):
    """A tooltip's JSON, or None when Wowhead has no such thing (404).
    Raises FetchFailed when the server can't be reached after a few tries,
    so the caller leaves it out of the cache and a later run asks again."""
    error = None
    for attempt in range(3):
        try:
            request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
            with urllib.request.urlopen(request, timeout=20) as response:
                data = json.load(response)
            time.sleep(WOWHEAD_DELAY)
            return data
        except urllib.error.HTTPError as e:
            if e.code == 404:
                time.sleep(WOWHEAD_DELAY)
                return None
            error = e
        except Exception as e:  # timeouts, resets, a page that isn't JSON
            error = e
        time.sleep(3 * (attempt + 1))
    raise FetchFailed(f"{url}: {error}")


def wowhead_name(kind, oid, locale):
    """The official name of a quest, npc, item or object in a client
    language: Classic data, but Italian from Retail (Classic has none, and
    Retail has it for what it kept). None when Wowhead lacks it."""
    env = 1 if locale == "itIT" else 4
    number = 0 if locale == "enUS" else WOWHEAD_LOCALES[locale]
    data = wowhead_tooltip(f"https://nether.wowhead.com/tooltip/{kind}/{oid}?dataEnv={env}&locale={number}")
    name = ((data or {}).get("name") or "").replace("\u00a0", " ").replace("\u202f", " ").strip()
    # "[Old quest name]" marks a quest the game dropped.
    if not name or (name.startswith("[") and name.endswith("]")):
        return None
    return name


def wowhead_npc_spot(npc_id):
    """Where Classic Wowhead puts an NPC: { name, map: { zone, coords } }."""
    data = wowhead_tooltip(f"https://nether.wowhead.com/classic/tooltip/npc/{npc_id}") or {}
    return {"name": data.get("name"), "map": data.get("map")}


def download(url, path):
    """A file from the web into a cache, unless it is there already."""
    if os.path.exists(path):
        return path
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(request, timeout=60) as response:
        data = response.read()
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path + ".tmp", "wb") as f:
        f.write(data)
    os.replace(path + ".tmp", path)
    return path


# ── cmangos Classic database dump (cmangos/classic-db, .sql.gz) ──────────

def _insert_rows(values):
    """The rows of an INSERT's "(...),(...)" as lists of strings."""
    i, n = 0, len(values)
    while i < n:
        if values[i] != "(":
            i += 1
            continue
        i += 1
        row, cur, quoted = [], [], False
        while i < n:
            c = values[i]
            if quoted:
                if c == "\\":
                    cur.append({"n": "\n", "r": "", "t": "\t", "0": ""}.get(values[i + 1], values[i + 1]))
                    i += 2
                    continue
                if c == "'":
                    if i + 1 < n and values[i + 1] == "'":
                        cur.append("'")
                        i += 2
                        continue
                    quoted = False
                    i += 1
                    continue
                cur.append(c)
                i += 1
                continue
            if c == "'":
                quoted = True
            elif c == ",":
                row.append("".join(cur).strip())
                cur = []
            elif c == ")":
                row.append("".join(cur).strip())
                i += 1
                break
            else:
                cur.append(c)
            i += 1
        yield row


def dump_rows(dump_path, tables):
    """(table, { column: value }) for every row of the named tables."""
    columns, table = {}, None
    with gzip.open(dump_path, "rt", encoding="utf-8", errors="replace") as f:
        for line in f:
            m = re.match(r"CREATE TABLE `(\w+)`", line)
            if m:
                table = m.group(1) if m.group(1) in tables else None
                if table:
                    columns[table] = []
                continue
            if table and not line.startswith("INSERT"):
                m = re.match(r"\s*`(\w+)`", line)
                if m:
                    columns[table].append(m.group(1))
                if line.startswith(")"):
                    table = None
                continue
            m = re.match(r"INSERT INTO `(\w+)`", line)
            if m and m.group(1) in tables and m.group(1) in columns:
                name = m.group(1)
                for row in _insert_rows(line[line.index("VALUES") + 6:]):
                    if row and row[0].isdigit():
                        yield name, dict(zip(columns[name], row))
