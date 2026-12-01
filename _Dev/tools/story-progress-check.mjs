#!/usr/bin/env node
// Runs story-harness.lua's progresscheck for every race and class a client
// has, and lists what it finds: chapters shown with nothing for the
// character, stories finished with no quest done, quests a turn-in doesn't
// find, Legacy challenges only on chapters the character doesn't see, and
// chapters that optional quests alone complete (see the harness's
// progresscheck). Exits 1 when anything is found.
//   node _Dev/tools/story-progress-check.mjs [root] [--client classic|tbc|forever|retail]
// Needs Lua 5.3 or newer (lua5.4, or lua when it is one).

import { spawnSync } from "node:child_process";
import path from "node:path";

const args = process.argv.slice(2);
const root = path.resolve(args.find((arg) => !arg.startsWith("--") && args[args.indexOf(arg) - 1] !== "--client") || ".");
const onlyClient = args.includes("--client") ? args[args.indexOf("--client") + 1] : null;
const harness = path.join(root, "_Dev", "tools", "story-harness.lua");

// Each client's toc and its characters: faction, race file, classes.
const CLASSIC_RACES = [
  ["Alliance", "Human", ["WARRIOR", "PALADIN", "ROGUE", "PRIEST", "MAGE", "WARLOCK"]],
  ["Alliance", "Dwarf", ["WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST"]],
  ["Alliance", "NightElf", ["WARRIOR", "HUNTER", "ROGUE", "PRIEST", "DRUID"]],
  ["Alliance", "Gnome", ["WARRIOR", "ROGUE", "MAGE", "WARLOCK"]],
  ["Horde", "Orc", ["WARRIOR", "HUNTER", "ROGUE", "SHAMAN", "WARLOCK"]],
  ["Horde", "Scourge", ["WARRIOR", "ROGUE", "PRIEST", "MAGE", "WARLOCK"]],
  ["Horde", "Tauren", ["WARRIOR", "HUNTER", "SHAMAN", "DRUID"]],
  ["Horde", "Troll", ["WARRIOR", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE"]],
];
const CLIENTS = {
  classic: { toc: "StoryMode_Vanilla.toc", characters: CLASSIC_RACES },
  tbc: {
    toc: "StoryMode_TBC.toc",
    characters: [
      ...CLASSIC_RACES,
      ["Alliance", "Draenei", ["WARRIOR", "PALADIN", "HUNTER", "PRIEST", "SHAMAN", "MAGE"]],
      ["Horde", "BloodElf", ["PALADIN", "HUNTER", "ROGUE", "PRIEST", "MAGE", "WARLOCK"]],
    ],
  },
  // WoW Forever adds the Skyborne, on either side, Forsaken paladins and
  // dwarf shamans.
  forever: {
    toc: "StoryMode_Camelot.toc",
    characters: [
      ...CLASSIC_RACES.map(([faction, race, classes]) =>
        [faction, race, race === "Scourge" ? [...classes, "PALADIN"] : race === "Dwarf" ? [...classes, "SHAMAN"] : classes]),
      ["Alliance", "Skyborne", ["WARRIOR", "HUNTER", "SHAMAN", "MAGE", "DRUID"]],
      ["Horde", "Skyborne", ["WARRIOR", "HUNTER", "SHAMAN", "MAGE", "DRUID"]],
    ],
  },
  // Retail's stories turn on class and faction far more than race: every
  // class on each side, and the allied races once each.
  retail: {
    toc: "StoryMode.toc",
    characters: [
      ["Alliance", "Human", ["WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT", "MAGE", "WARLOCK", "MONK"]],
      ["Alliance", "NightElf", ["DRUID", "DEMONHUNTER"]],
      ["Alliance", "Draenei", ["SHAMAN"]],
      ["Alliance", "Dracthyr", ["EVOKER"]],
      ["Horde", "Orc", ["WARRIOR", "HUNTER", "ROGUE", "DEATHKNIGHT", "SHAMAN", "MAGE", "WARLOCK", "MONK"]],
      ["Horde", "BloodElf", ["PALADIN", "PRIEST", "DEMONHUNTER"]],
      ["Horde", "Tauren", ["DRUID"]],
      ["Horde", "Dracthyr", ["EVOKER"]],
      ...["Dwarf", "Gnome", "Worgen", "VoidElf", "LightforgedDraenei", "DarkIronDwarf", "KulTiran", "Mechagnome", "EarthenDwarf"]
        .map((race) => ["Alliance", race, ["WARRIOR"]]),
      ...["Scourge", "Troll", "Goblin", "Nightborne", "HighmountainTauren", "MagharOrc", "ZandalariTroll", "Vulpera"]
        .map((race) => ["Horde", race, ["WARRIOR"]]),
    ],
  },
};

function findLua() {
  for (const command of ["lua5.4", "lua"]) {
    const result = spawnSync(command, ["-v"], { encoding: "utf8" });
    const version = `${result.stdout || ""}${result.stderr || ""}`.match(/Lua 5\.(\d+)/);
    if (!result.error && version && Number(version[1]) >= 3) return command;
  }
  return null;
}

const lua = findLua();
if (!lua) {
  console.error("story-progress-check needs Lua 5.3 or newer (lua5.4, or lua as one).");
  process.exit(1);
}

// problem line -> the characters that hit it
const problems = new Map();
const failures = [];
let runs = 0;
for (const [client, { toc, characters }] of Object.entries(CLIENTS)) {
  if (onlyClient && client !== onlyClient) continue;
  for (const [faction, race, classes] of characters) {
    for (const playerClass of classes) {
      runs++;
      const who = `${client} ${faction} ${race} ${playerClass}`;
      const result = spawnSync(lua, [harness, root, toc, client, "/dev/null", faction, "progresscheck", race, "2"], {
        cwd: root,
        encoding: "utf8",
        env: { ...process.env, CLASS: playerClass },
        maxBuffer: 16 * 1024 * 1024,
      });
      if (result.status !== 0) {
        failures.push({ who, error: (result.stderr || result.stdout || "").trim().split("\n").slice(-3).join(" ") });
        continue;
      }
      for (const line of result.stdout.split("\n")) {
        if (!line.startsWith("PROBLEM ")) continue;
        const key = line.slice("PROBLEM ".length);
        if (!problems.has(key)) problems.set(key, []);
        problems.get(key).push(who);
      }
    }
  }
}

const report = {
  runs,
  problems: [...problems.entries()].map(([problem, who]) => ({
    problem,
    characters: who.length > 4 ? [...who.slice(0, 4), `and ${who.length - 4} more`] : who,
  })),
  failures,
};
console.log(JSON.stringify(report, null, 2));
process.exit(report.problems.length || failures.length ? 1 : 0);
