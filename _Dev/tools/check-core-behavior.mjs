import { readFile } from "node:fs/promises";
import { spawnSync } from "node:child_process";

const root = process.argv[2] || process.cwd();
const tocFiles = ["StoryMode.toc", "StoryMode_Vanilla.toc", "StoryMode_TBC.toc", "StoryMode_Camelot.toc"];
const requiredModules = [
  "Code\\Core\\Scheduler.lua",
  "Code\\Core\\StoryState.lua",
  "Code\\Core\\Events.lua",
  "Code\\UI\\Pools.lua",
  "Code\\UI\\Tooltip.lua",
  "Code\\UI\\LoadingScreenBrowser.lua",
  "Code\\UI\\StorySearch.lua",
  "Code\\UI\\StoryList.lua",
];
const maxStoryModeLocals = 160;

const findings = [];

function normalizeLine(line) {
  return line.trim().replace(/\//g, "\\");
}

for (const tocFile of tocFiles) {
  const content = await readFile(`${root}/${tocFile}`, "utf8");
  const lines = content.split(/\r?\n/).map(normalizeLine).filter(Boolean);
  for (const module of requiredModules) {
    if (!lines.includes(module)) {
      findings.push(`${tocFile} does not load ${module}`);
    }
  }

  const storyModeIndex = lines.indexOf("Code\\StoryMode.lua");
  for (const module of requiredModules) {
    const moduleIndex = lines.indexOf(module);
    if (moduleIndex >= 0 && storyModeIndex >= 0 && moduleIndex > storyModeIndex) {
      findings.push(`${tocFile} loads ${module} after Code\\StoryMode.lua`);
    }
  }
}

const eventsLua = await readFile(`${root}/Code/Core/Events.lua`, "utf8");
if (!eventsLua.includes("|Hquest:(%d+)")) {
  findings.push("Code/Core/Events.lua quest accepted system-message filter does not recognize linked quest IDs");
}
if (!eventsLua.includes("NormalizeQuestAcceptedMessageQuestName")) {
  findings.push("Code/Core/Events.lua quest accepted system-message filter does not normalize linked quest names");
}

// The Retail engine (Retail and WoW Forever) forbids addons the combat log;
// registering it raises the "blocked from an action" popup.
for (const match of eventsLua.matchAll(/RegisterEvent\(\s*["']COMBAT_LOG_EVENT(?:_UNFILTERED)?["']/g)) {
  const guard = eventsLua.slice(Math.max(0, match.index - 400), match.index);
  if (!/if\s+SM\.IsClassicClient\(\)/.test(guard)) {
    findings.push("Code/Core/Events.lua registers the combat log outside an SM.IsClassicClient() check");
  }
}

const tooltipLua = await readFile(`${root}/Code/UI/Tooltip.lua`, "utf8");
if (/["']Fonts[\\/]/.test(tooltipLua)) {
  findings.push("Code/UI/Tooltip.lua hardcodes a font path; use Blizzard font objects so non-Latin locales render correctly");
}

const luac = spawnSync("luac", ["-l", "-p", "Code/StoryMode.lua"], {
  cwd: root,
  encoding: "utf8",
});
if (luac.status !== 0) {
  findings.push(`luac failed for Code/StoryMode.lua: ${luac.stderr || luac.stdout}`);
} else {
  const header = luac.stdout.split(/\r?\n/).find((line) => line.includes(" locals,"));
  const match = header && header.match(/,\s+(\d+)\s+locals,/);
  const locals = match ? Number(match[1]) : null;
  if (locals == null) {
    findings.push("Could not read Code/StoryMode.lua local count from luac output");
  } else if (locals > maxStoryModeLocals) {
    findings.push(`Code/StoryMode.lua uses ${locals} locals; expected <= ${maxStoryModeLocals}`);
  }
}

if (findings.length > 0) {
  console.error(JSON.stringify({ findings }, null, 2));
  process.exit(1);
}

console.log(JSON.stringify({
  tocFiles: tocFiles.length,
  requiredModules: requiredModules.length,
  maxStoryModeLocals,
  findings: [],
}, null, 2));
