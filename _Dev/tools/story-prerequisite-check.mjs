#!/usr/bin/env node
// Checks that the stories send players to quests in an order the game allows:
// what each quest needs first, as Questie's public quest data has it, against
// what the addon itself does. story-harness.lua's prereqcheck plays every
// story through the addon's own lock and next-quest code, for every race and
// class a client has.
//   node _Dev/tools/story-prerequisite-check.mjs [root] [--client classic|tbc|forever|retail]
//       [--story "The Scarlet Crusade"] [--leads] [--refresh]
//
// Problems (exit 1):
//   early   a card opens, with Track Quest, while a quest the game wants done
//           first isn't. Name that quest in afterQuest, or put it before.
//   never   a card stays locked with every other quest done
//   next    the story's next quest is one its own card calls locked, or one
//           the game doesn't offer yet
//   stuck   the next quest stays the same once it's done
// Leads (--leads lists them; they don't fail the check):
//   missing the game wants a quest first that isn't in the story. Often the
//           story just picks the chain up halfway. Sometimes the story should
//           have it: Duskwing needs three errands for Nathanos.
//   either  any one of several quests will do, and the story has only some
//           of them, so its cards can't tell
//   unknown Questie doesn't have the quest, so nothing is checked for it
//
// Questie is sometimes wrong. _Dev/quest-prerequisite-exceptions.json lists
// the quest pairs to leave out, each with the reason; a pair that no longer
// matches anything is reported, so the list stays short.
//
// --refresh reads Questie's data again (github.com/Questie/QuestieDB) into
// .forever-scan-cache, which git ignores: its license doesn't clearly let us
// pass it on. The files are read as text and never run. Retail has no such
// data here, so only never, next and stuck are checked there.
// Needs Lua 5.3 or newer (lua5.4, or lua when it is one).

import { existsSync } from "node:fs";
import { mkdir, readFile, writeFile } from "node:fs/promises";
import path from "node:path";
import { CLIENTS, runCharacters, shortList } from "./story-characters.mjs";

const VALUE_OPTIONS = ["--client", "--story"];
const args = process.argv.slice(2);
const option = (name) => (args.includes(name) ? args[args.indexOf(name) + 1] : null);
const root = path.resolve(args.find((arg, index) => !arg.startsWith("--") && !VALUE_OPTIONS.includes(args[index - 1])) || ".");
const cacheDir = path.join(root, ".forever-scan-cache");
const exceptionsFile = path.join(root, "_Dev", "quest-prerequisite-exceptions.json");

// ── Questie's data ──────────────────────────────────────────────────────
// A client's quests, then the corrections Questie lays over them, in order.
const QUESTIE = "https://raw.githubusercontent.com/Questie/QuestieDB/master/";
const SOURCES = {
  classic: ["data/Classic/classicQuestDB.lua", "src/corrections/Era/classicQuestFixes.lua"],
  tbc: ["data/TBC/tbcQuestDB.lua", "src/corrections/Era/classicQuestFixes.lua", "src/corrections/Tbc/tbcQuestFixes.lua"],
  forever: ["data/Forever/foreverQuestDB.lua", "src/corrections/Forever/legacy/classicQuestFixes.lua",
    "src/corrections/Forever/generated/foreverBaseQuest.lua", "src/corrections/Forever/foreverQuestFixes.lua"],
};
// Questie's race and class bits, as the harness's characters are named.
const RACES = { HUMAN: [0, "Human"], ORC: [1, "Orc"], DWARF: [2, "Dwarf"], NIGHT_ELF: [3, "NightElf"], UNDEAD: [4, "Scourge"], TAUREN: [5, "Tauren"],
  GNOME: [6, "Gnome"], TROLL: [7, "Troll"], BLOOD_ELF: [9, "BloodElf"], DRAENEI: [10, "Draenei"],
  SKYBORNE_ALLIANCE: [32, "SkyborneAlliance"], SKYBORNE_HORDE: [33, "SkyborneHorde"] };
const CLASSES = { WARRIOR: [0, "WARRIOR"], PALADIN: [1, "PALADIN"], HUNTER: [2, "HUNTER"], ROGUE: [3, "ROGUE"], PRIEST: [4, "PRIEST"],
  SHAMAN: [6, "SHAMAN"], MAGE: [7, "MAGE"], WARLOCK: [8, "WARLOCK"], DRUID: [10, "DRUID"] };
const maskOf = (table, names) => names.reduce((mask, name) => mask | (1n << BigInt(table[name][0])), 0n);
const SUMS = {
  ALL_ALLIANCE: maskOf(RACES, ["HUMAN", "DWARF", "NIGHT_ELF", "GNOME", "DRAENEI", "SKYBORNE_ALLIANCE"]),
  ALL_HORDE: maskOf(RACES, ["ORC", "UNDEAD", "TAUREN", "TROLL", "BLOOD_ELF", "SKYBORNE_HORDE"]),
  ALL_CLASSES: maskOf(CLASSES, Object.keys(CLASSES)),
  NONE: 0n,
};

const numbers = (text) => (text.match(/-?\d+/g) || []).map(Number);

// "raceIDs.ALL_HORDE - raceIDs.UNDEAD" as a mask; 0 means anyone.
function readMask(text, table) {
  let mask = 0n;
  for (const [, sign, name, number] of text.matchAll(/([+-]?)\s*(?:\w+\.([A-Z_]+)|(\d+))/g)) {
    const bits = number !== undefined ? BigInt(number) : SUMS[name] ?? (table[name] ? 1n << BigInt(table[name][0]) : null);
    if (bits === null) throw new Error(`Questie names a race or class this tool doesn't know: ${name}`);
    mask = sign === "-" ? mask & ~bits : mask | bits;
  }
  return mask;
}

// A database line's fields, split at its top-level commas.
function splitFields(line) {
  const fields = [];
  let depth = 0;
  let start = line.indexOf("{") + 1;
  let quote = null;
  for (let i = start; i < line.length; i++) {
    const char = line[i];
    if (quote) {
      if (char === "\\") i++;
      else if (char === quote) quote = null;
    } else if (char === '"' || char === "'") quote = char;
    else if (char === "{") depth++;
    else if (char === "}" && depth > 0) depth--;
    else if ((char === "," && depth === 0) || char === "}") {
      fields.push(line.slice(start, i));
      start = i + 1;
      if (char === "}") break;
    }
  }
  return fields;
}

function readDatabase(text, quests) {
  for (const line of text.split("\n")) {
    const id = line.match(/^\[(\d+)\] ?= ?\{/)?.[1];
    if (!id) continue;
    // Fields by Questie's questKeys, counted from 1.
    const field = splitFields(line);
    const list = (key) => (field[key - 1]?.startsWith("{") ? numbers(field[key - 1]) : []);
    quests.set(Number(id), {
      name: (field[0] || "").slice(1, -1).replace(/\\(.)/g, "$1"),
      races: /^\d+$/.test(field[5]) ? BigInt(field[5]) : 0n,
      classes: /^\d+$/.test(field[6]) ? BigInt(field[6]) : 0n,
      all: list(12), any: list(13), exclusiveTo: list(16),
    });
  }
}

// A corrections file: each quest's fields one to a line, replacing what came
// before. The per-faction corrections at its end replace them for one side
// only, so both sides' quests go in together as alternatives.
function readCorrections(text, quests) {
  const factionPart = text.search(/function \w+:(?:LoadFactionFixes|LoadDynamic)\b/);
  const bySide = new Map();
  let quest = null;
  let id = null;
  let offset = 0;
  for (const line of text.split("\n")) {
    const side = factionPart >= 0 && offset > factionPart;
    offset += line.length + 1;
    const entry = line.match(/^ {8}\[(\d+)\] = \{/);
    if (entry) {
      id = Number(entry[1]);
      if (!quests.has(id)) quests.set(id, { name: "", races: 0n, classes: 0n, all: [], any: [], exclusiveTo: [] });
      quest = quests.get(id);
      continue;
    }
    const field = line.match(/^ {12}\[questKeys\.(\w+)\] = (.*?),?\s*(?:--.*)?$/);
    if (!field || !quest) continue;
    const [, key, value] = field;
    if (side) {
      if (key === "preQuestSingle") bySide.set(id, [...(bySide.get(id) || []), ...numbers(value)]);
      continue;
    }
    if (key === "preQuestSingle") quest.any = numbers(value);
    else if (key === "preQuestGroup") quest.all = numbers(value);
    else if (key === "exclusiveTo") quest.exclusiveTo = numbers(value);
    else if (key === "requiredRaces") quest.races = readMask(value, RACES);
    else if (key === "requiredClasses") quest.classes = readMask(value, CLASSES);
    else if (key === "name") quest.name = value.slice(1, -1).replace(/\\(.)/g, "$1");
  }
  for (const [questID, any] of bySide) quests.get(questID).any = any;
}

const dataFile = (client) => path.join(cacheDir, `quest-prerequisites-${client}.tsv`);

// One line a quest: ID, what it needs (each need's alternatives joined by |,
// the needs by commas), its races, its classes, its name. A negative ID means
// the quest only has to be in the log, which the stories don't wait for.
async function refresh(clients) {
  const texts = new Map();
  for (const file of new Set(clients.flatMap((client) => SOURCES[client]))) {
    const response = await fetch(QUESTIE + file, { signal: AbortSignal.timeout(120000) });
    if (!response.ok) throw new Error(`${file}: HTTP ${response.status}`);
    texts.set(file, await response.text());
  }
  await mkdir(cacheDir, { recursive: true });
  for (const client of clients) {
    const quests = new Map();
    const [database, ...corrections] = SOURCES[client];
    readDatabase(texts.get(database), quests);
    for (const file of corrections) readCorrections(texts.get(file), quests);
    const names = (mask, table) => Object.values(table).filter(([bit]) => mask & (1n << BigInt(bit))).map(([, name]) => name).join(",");
    const lines = [...quests].sort(([a], [b]) => a - b).map(([id, quest]) => {
      const needs = quest.any.length && quest.any.every((need) => need > 0) ? [quest.any] : [];
      // A quest of a group also counts when one that rules it out is done.
      for (const need of quest.all) if (need > 0) needs.push([need, ...(quests.get(need)?.exclusiveTo || []).filter((other) => other !== id)]);
      return [id, needs.map((need) => need.join("|")).join(","), names(quest.races, RACES), names(quest.classes, CLASSES), quest.name].join("\t");
    });
    const withNeeds = lines.filter((line) => line.split("\t")[1]).length;
    if (lines.length < 4000 || withNeeds < 1000) throw new Error(`Questie's ${client} data reads as ${lines.length} quests, ${withNeeds} with prerequisites: its layout must have changed.`);
    await writeFile(dataFile(client), `${lines.join("\n")}\n`);
    console.error(`${client}: ${lines.length} quests, ${withNeeds} with prerequisites.`);
  }
}

// ── The check ───────────────────────────────────────────────────────────
const clients = option("--client") ? [option("--client")] : Object.keys(CLIENTS);
if (!clients.every((client) => CLIENTS[client])) {
  console.error(`No client called ${clients[0]}: use ${Object.keys(CLIENTS).join(", ")}.`);
  process.exit(1);
}
const stale = clients.filter((client) => SOURCES[client] && (args.includes("--refresh") || !existsSync(dataFile(client))));
if (stale.length) await refresh(stale);

const exceptions = existsSync(exceptionsFile) ? JSON.parse(await readFile(exceptionsFile, "utf8")).exceptions : [];
const used = new Set();
const story = option("--story");
const results = await runCharacters(root, "prereqcheck", {
  clients,
  env: (client) => ({ LEVEL: "90", STORY: story || "", PREREQS: SOURCES[client] ? dataFile(client) : "" }),
});

const found = { PROBLEM: new Map(), LEAD: new Map() };
const failures = [];
for (const { who, client, output, error } of results) {
  if (error !== null || !/^CHECKED /m.test(output)) {
    failures.push({ who, error: error || "the harness ended early" });
    continue;
  }
  for (const line of output.split("\n")) {
    // PROBLEM or LEAD, kind, quest, the quest it needs (0: none), then text.
    const [type, kind, quest, needs, text] = line.split("\t");
    if (!found[type]) continue;
    const exception = exceptions.findIndex((e) => e.quest === Number(quest) && needs.split("|").map(Number).includes(e.needs) && (!e.client || e.client === client));
    if (exception >= 0) {
      used.add(exception);
      continue;
    }
    const key = `${kind} | ${text}`;
    if (!found[type].has(key)) found[type].set(key, []);
    found[type].get(key).push(who);
  }
}
const list = (map) => [...map].map(([problem, who]) => ({ problem, characters: shortList(who) }));
const count = (map, kind) => [...map.keys()].filter((key) => key.startsWith(`${kind} |`)).length;
// Only a full run can tell that an exception matches nothing.
const unused = story || option("--client") || failures.length ? [] : exceptions.filter((_, index) => !used.has(index));
console.log(JSON.stringify({
  runs: results.length,
  problems: list(found.PROBLEM),
  unusedExceptions: unused,
  leads: args.includes("--leads") ? list(found.LEAD) : Object.fromEntries(["missing", "either", "unknown"].map((kind) => [kind, count(found.LEAD, kind)])),
  failures,
}, null, 2));
process.exitCode = found.PROBLEM.size || unused.length || failures.length ? 1 : 0;
