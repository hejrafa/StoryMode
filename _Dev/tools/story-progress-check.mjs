#!/usr/bin/env node
// Runs story-harness.lua's progresscheck for every race and class a client
// has, and lists what it finds: chapters shown with nothing for the
// character, stories finished with no quest done, quests a turn-in doesn't
// find, Legacy challenges only on chapters the character doesn't see, and
// chapters that optional quests alone complete (see the harness's
// progresscheck). Exits 1 when anything is found.
//   node _Dev/tools/story-progress-check.mjs [root] [--client classic|tbc|forever|retail]
// Needs Lua 5.3 or newer (lua5.4, or lua when it is one).

import path from "node:path";
import { runCharacters, shortList } from "./story-characters.mjs";

const args = process.argv.slice(2);
const root = path.resolve(args.find((arg) => !arg.startsWith("--") && args[args.indexOf(arg) - 1] !== "--client") || ".");
const onlyClient = args.includes("--client") ? args[args.indexOf("--client") + 1] : null;

// problem line -> the characters that hit it
const problems = new Map();
const failures = [];
const results = await runCharacters(root, "progresscheck", onlyClient ? { clients: [onlyClient] } : {});
for (const { who, output, error } of results) {
  if (error !== null) {
    failures.push({ who, error });
    continue;
  }
  for (const line of output.split("\n")) {
    if (!line.startsWith("PROBLEM ")) continue;
    const key = line.slice("PROBLEM ".length);
    if (!problems.has(key)) problems.set(key, []);
    problems.get(key).push(who);
  }
}

const report = {
  runs: results.length,
  problems: [...problems.entries()].map(([problem, who]) => ({ problem, characters: shortList(who) })),
  failures,
};
console.log(JSON.stringify(report, null, 2));
process.exit(report.problems.length || failures.length ? 1 : 0);
