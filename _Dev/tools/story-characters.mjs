// Who the story checks play as: each client's .toc and its characters
// (faction, race file, classes), and the Lua that runs story-harness.lua.
// Shared by story-progress-check.mjs and story-prerequisite-check.mjs.

import { spawn, spawnSync } from "node:child_process";
import { availableParallelism } from "node:os";
import path from "node:path";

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
export const CLIENTS = {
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

// Lua 5.3 or newer: lua5.4, or lua when it is one.
export function findLua() {
  for (const command of ["lua5.4", "lua"]) {
    const result = spawnSync(command, ["-v"], { encoding: "utf8" });
    const version = `${result.stdout || ""}${result.stderr || ""}`.match(/Lua 5\.(\d+)/);
    if (!result.error && version && Number(version[1]) >= 3) return command;
  }
  return null;
}

// Runs one harness mode for every character of the clients asked for, as many
// at once as the machine has cores: [{ who, client, output, error }], in the
// order of CLIENTS. env(client) adds to a run's environment.
export async function runCharacters(root, mode, { clients = Object.keys(CLIENTS), env = () => ({}) } = {}) {
  const lua = findLua();
  if (!lua) throw new Error("The story checks need Lua 5.3 or newer (lua5.4, or lua as one).");
  const harness = path.join(root, "_Dev", "tools", "story-harness.lua");
  const runs = clients.flatMap((client) => CLIENTS[client].characters.flatMap(([faction, race, classes]) =>
    classes.map((playerClass) => ({ client, faction, race, playerClass, who: `${client} ${faction} ${race} ${playerClass}` }))));
  const results = new Array(runs.length);
  let next = 0;
  const worker = async () => {
    while (next < runs.length) {
      const index = next++;
      const { client, faction, race, playerClass, who } = runs[index];
      results[index] = await new Promise((resolve) => {
        const child = spawn(lua, [harness, root, CLIENTS[client].toc, client, "/dev/null", faction, mode, race, "2"],
          { cwd: root, env: { ...process.env, ...env(client), CLASS: playerClass } });
        let output = "";
        let errors = "";
        child.stdout.setEncoding("utf8").on("data", (text) => { output += text; });
        child.stderr.setEncoding("utf8").on("data", (text) => { errors += text; });
        child.on("error", (error) => resolve({ who, client, output, error: error.message }));
        child.on("close", (code) => resolve({ who, client, output, error: code === 0 ? null : (errors || output).trim().split("\n").slice(-3).join(" ") }));
      });
    }
  };
  await Promise.all(Array.from({ length: availableParallelism() }, worker));
  return results;
}

// The first few characters of a list, and how many more there are.
export function shortList(who) {
  return who.length > 4 ? [...who.slice(0, 4), `and ${who.length - 4} more`] : who;
}
