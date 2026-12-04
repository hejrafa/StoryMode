# Chapter authoring tools

These scripts add chapters, or quests in chapters, to a story's data file, with every string in all 11 locale files. The class stories' Classic chapters were written with them.

They need Python 3 and its standard library only. Run them with `python3 -I` from anywhere: they find the addon from their own location.

## Caches

They keep what they fetch out of git:

- `.authoring-cache/`
  - `names.json`: official names per client language. The key is `locale|kind|id` and the value is `{ english, name }`.
  - `npc-spots.json`: where quest givers stand, from Classic Wowhead tooltips.
  - `places.json`: area names per client language.
- `.forever-scan-cache/`, which the `forever-*` tools share:
  - `cmangos.json`: creature models for portraits. Built by `forever-quest-scan.mjs models --cmangos <ClassicDB.sql.gz>`.
  - `AreaTable-<build>*.csv`: WoW Forever's area names, from wago.tools.

## The workflow

1. **Read the quests.** This writes each quest's texts, levels, masks and chain links. It also prints the items, creatures and objects the quests ask for, as `kind:id` terms for step 3.
   ```bash
   python3 -I _Dev/tools/authoring/cmangos-extract.py ClassicDB.sql.gz quests.json 9051 9052 9053
   ```
2. **Write a spec** (format below): the chapters, their summaries and journal entries, and their quests.
3. **Fetch names and givers' spots.** This fetches the quests' and givers' official names, the givers' map spots, and the names of any terms you pass. Wowhead is asked only for what the cache lacks, one request a second.
   ```bash
   python3 -I _Dev/tools/authoring/fetch-wowhead.py spec.json item:22432 item:22444
   ```
4. **Add the chapters.** This writes the data file: quest lines with map pins, portraits for givers that have none (`npcDisplayIDs`), and chapter icons. It also writes `spec.english.json`, the new English strings. It prints any giver with no map spot.
   ```bash
   python3 -I _Dev/tools/authoring/add-chapters.py spec.json
   ```
5. **Look up places** used in `"NPC, Place"` locations:
   ```bash
   python3 -I _Dev/tools/authoring/place-names.py "Un'Goro Crater" Darnassus
   ```
6. **Translate.** Write a draft (format below) of the summaries and entries in each language, then build it:
   ```bash
   python3 -I _Dev/tools/authoring/build-translations.py draft.json translations.json
   ```
7. **Write every locale file:**
   ```bash
   python3 -I _Dev/tools/authoring/add-translations.py spec.json translations.json
   ```
   - Each `PROBLEM` line is a string with no translation. Add it to the draft's `_names`, rebuild and run this step again.
   - A string a locale file already has is never written twice.
8. **Correct translations** that are already in the locale files:
   ```bash
   python3 -I _Dev/tools/authoring/update-translations.py fixes.json
   ```
   `fixes.json` has the same shape as `translations.json`.

Then run the usual checks:

- `localization-audit.mjs`
- `validate-story-data.mjs`
- `story-progress-check.mjs`

Check that every giver has a portrait. Also check Italian names: Wowhead's Retail data sometimes reuses an ID for another NPC, so an Italian name can be wrong.

## Spec

The spec is a JSON object:

```json
{
  "file": "Data/ClassQuests/ClassicDruidQuestData.lua",
  "chapters": [
    {
      "after": "Cat Form",
      "comment": ["Comment lines above the chapter."],
      "chapter": "A Better Ingredient",
      "requiredLevel": 52,
      "icon": "Interface\\Icons\\inv_staff_28",
      "iconNote": "Moonshadow Stave",
      "summary": "What the chapter is about, before it starts.",
      "recap": "The journal entry.\n\nParagraphs split by a blank line.",
      "quests": [
        {"id": 9063, "name": "Torwa Pathfinder", "npc": "Mathrengyl Bearwalker", "npcId": 4217,
         "faction": "Alliance", "optional": true, "place": "Darnassus"},
        {"id": 9053, "name": "A Better Ingredient", "npc": "Torwa Pathfinder", "npcId": 9619,
         "instance": "dungeon", "place": "Un'Goro Crater"}
      ]
    },
    {"extend": "Cat Form", "afterQuest": 5061, "quests": []}
  ]
}
```

### A new chapter

- **Where it goes:** `after` or `before` another chapter, or at the end when neither is given.
- **Fields:**
  - `chapter` and `requiredLevel`.
  - Optional: `faction` and `comment`.
  - `summary` and `recap`, or their `Alliance`/`Horde` variants (`summaryAlliance`, `recapHorde`, and so on).
  - `gameVersions`: written as Lua text, for example `"{ forever = true }"`.
  - `icon`: a file ID or a texture path. `iconNote` is the comment after it.

### Quests added to a chapter the story already has

- Set `extend` to the chapter's name.
- The quests go first in its list, or after the line of quest `afterQuest`.

### Quest fields

- `id`, `name` and `npc`.
- `npcId`: used for the giver's map pin, portrait and official names.
  - Map pins take Classic Wowhead's coordinates. Story data keeps every spot in the Classic Era map frame, because WoW Forever redrew Stormwind, Mulgore, Eastern Plaguelands and Redridge and Story Mode converts those on Forever (`foreverRedrawnMaps` in `Code/Core/Compatibility.lua`). For an NPC only Forever has, convert Wowhead Forever's coordinates on those four maps back to the Classic frame by hand.
- Optional:
  - `altIds`
  - `race` and `excludeRace`: one race file, or a list.
  - `faction`
  - `optional: true`
  - `instance`: `dungeon` or `raid`.
  - `gameVersions`: Lua text.
- `place`: makes the quest's location `"NPC, Place"`. With `placeOnly: true` it is just `"Place"`, and that string needs a translation in the draft's `_names`.

## Translation draft

```json
{
  "_keys": {"A": "English summary", "B": "English journal entry"},
  "_npcs": {"Torwa": 9619},
  "_names": {"itIT": {"Torwa Pathfinder": "Torwa Trova Vie"}},
  "deDE": {"A": "{Torwa}, ein Jäger, ...", "B": "..."}
}
```

**Letters.** Each letter stands for one English text. Each locale's texts use the same letters.

**NPC names.** `{Name}` is filled with the NPC's official name in that language, from `names.json`:

- `{NameShort}` is the first part of the name and `{NameLast}` the last part. In Chinese, the parts are split at the middle dot.
- Latin American Spanish falls back to Spain's name.
- In Korean, the particle after a name is set to the form the name needs.

**`_names`** gives strings per locale as they are: quest or NPC names Wowhead lacks, and corrections.
