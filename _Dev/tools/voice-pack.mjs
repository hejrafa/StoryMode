// Recorded journal narration for a voice pack, an addon of its own beside
// Story Mode: StoryMode_Voices_enUS unless --pack names another folder
// (Code/Core/VoicePacks.lua says how the journal uses it).
//
//   node _Dev/tools/voice-pack.mjs text <story data file> <Alliance|Horde> <male|female>
//     Prints the story's journal lines to record, in reading order, a blank
//     line between them. Record them in one go, or one file per line.
//
//   node _Dev/tools/voice-pack.mjs add <story data file> <Alliance|Horde> <voice> <recording.mp3 | folder> [--model file]
//     Cuts the recording into one file per line, <pack>/Voices/<Story>/<voice>_NN.mp3,
//     and enters them in <pack>/VoicePack.lua. voice is the race file and
//     sex the game reports: Scourge_male, Human_female, ... A folder holds one
//     file per line instead, in name order, and must hold as many files as
//     the journal has lines.
//     One recording is cut where its lines meet: whisper.cpp (whisper-cli)
//     times each word, and the words are matched to the journal's text. The
//     model is --model, or $WHISPER_MODEL, or
//     ~/.cache/whisper.cpp/ggml-large-v3-turbo.bin. A recording whose words
//     don't follow the journal (a line left out, a different text) is refused
//     rather than cut wrong.
//
// Run it from the addon folder. Needs lua, ffmpeg and ffprobe, and
// whisper-cli for one-file recordings.
import { spawnSync } from "node:child_process";
import { mkdir, mkdtemp, readFile, readdir, rm, stat, writeFile } from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { escapeLuaString } from "./locale-utils.mjs";

const root = process.cwd();
const args = process.argv.slice(2);
const packAt = args.indexOf("--pack");
const packRoot = path.resolve(packAt >= 0 ? args.splice(packAt, 2)[1] : path.join(root, "..", "StoryMode_Voices_enUS"));
const packFile = path.join(packRoot, "VoicePack.lua");
const toolDir = path.dirname(fileURLToPath(import.meta.url));
const DEFAULT_MODEL = path.join(os.homedir(), ".cache", "whisper.cpp", "ggml-large-v3-turbo.bin");

function run(command, args, input) {
  const result = spawnSync(command, args, { encoding: "utf8", input, maxBuffer: 64 * 1024 * 1024 });
  if (result.error) throw new Error(`${command}: ${result.error.message}`);
  if (result.status !== 0) throw new Error(`${command} ${args.join(" ")} failed:\n${result.stderr || result.stdout}`);
  return result.stdout + result.stderr;
}

function journalLines(dataFile, faction, sex) {
  const out = run("lua", [path.join(toolDir, "journal-lines.lua"), dataFile, faction, sex]);
  return out.split("\n").filter(Boolean).map((line) => JSON.parse(line));
}

function sexOfVoice(voice) {
  const match = /^[A-Za-z]+_(male|female)$/.exec(voice || "");
  if (!match) throw new Error(`voice must be a race file and sex, like Scourge_male (got ${voice})`);
  return match[1];
}

function duration(file) {
  const out = run("ffprobe", ["-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", file]);
  return Number(out.trim());
}

// The quiet stretches of at least minQuiet seconds: [{ start, end }].
function quietParts(file, minQuiet) {
  const out = run("ffmpeg", ["-hide_banner", "-nostats", "-i", file, "-af", `silencedetect=noise=-40dB:d=${minQuiet}`, "-f", "null", "-"]);
  const found = [];
  let start = null;
  for (const match of out.matchAll(/silence_(start|end): ([0-9.]+)/g)) {
    if (match[1] === "start") start = Number(match[2]);
    else if (start !== null) { found.push({ start, end: Number(match[2]) }); start = null; }
  }
  return found;
}

// Words as the matching compares them: lower case, letters and digits.
function words(text) {
  return text.toLowerCase().replace(/['\u2019]/g, "").split(/[^a-z0-9]+/).filter(Boolean);
}

// Each word the recording says, and when: [{ word, from, to }] in seconds.
async function transcribe(recording, model) {
  const dir = await mkdtemp(path.join(os.tmpdir(), "voice-pack-"));
  try {
    const wav = path.join(dir, "recording.wav");
    run("ffmpeg", ["-hide_banner", "-loglevel", "error", "-y", "-i", recording, "-ar", "16000", "-ac", "1", "-c:a", "pcm_s16le", wav]);
    run("whisper-cli", ["-m", model, "-f", wav, "-l", "en", "-ml", "1", "-sow", "-oj", "-np", "-of", path.join(dir, "recording")]);
    const json = JSON.parse(await readFile(path.join(dir, "recording.json"), "utf8"));
    const spoken = [];
    for (const segment of json.transcription) {
      for (const word of words(segment.text)) {
        spoken.push({ word, from: segment.offsets.from / 1000, to: segment.offsets.to / 1000 });
      }
    }
    return spoken;
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
}

// The longest run of words the two lists share, in order: [textIndex, spokenIndex].
function sharedWords(text, spoken) {
  const n = text.length, m = spoken.length;
  const longest = Array.from({ length: n + 1 }, () => new Uint16Array(m + 1));
  for (let i = n - 1; i >= 0; i--) {
    for (let j = m - 1; j >= 0; j--) {
      longest[i][j] = text[i] === spoken[j] ? longest[i + 1][j + 1] + 1 : Math.max(longest[i + 1][j], longest[i][j + 1]);
    }
  }
  const pairs = [];
  for (let i = 0, j = 0; i < n && j < m;) {
    if (text[i] === spoken[j]) { pairs.push([i, j]); i++; j++; }
    else if (longest[i + 1][j] >= longest[i][j + 1]) i++;
    else j++;
  }
  return pairs;
}

// Where one recording of all the lines is cut, each line keeping a moment of
// the pause either side (the journal puts its own pause between lines).
// Words the recording says that match the journal's anchor the lines. The
// words between two anchors that matched nothing (a name misheard, a short
// title said differently) are shared out in order: the rest of the first
// line, any short lines between, the start of the next. A cut goes in the
// longest quiet stretch between the two words it falls between. A line of
// more than four words of which the recording says too few stops it.
async function cutsByWords(recording, lines, model) {
  const spoken = await transcribe(recording, model);
  const text = [];
  lines.forEach((line, l) => { for (const word of words(line.text)) text.push({ word, line: l }); });
  const spokenAt = new Map(sharedWords(text.map((t) => t.word), spoken.map((s) => s.word)));

  const info = lines.map(() => ({ total: 0, matched: 0, first: null, last: null, head: 0, tail: 0 }));
  text.forEach((t, i) => {
    const line = info[t.line];
    const at = spokenAt.get(i);
    line.total++;
    if (at === undefined) {
      if (line.first === null) line.head++; else line.tail++;
      return;
    }
    line.matched++;
    if (line.first === null) line.first = at;
    line.last = at;
    line.tail = 0;
  });
  info.forEach((line, l) => {
    const enough = line.total <= 4 || line.matched >= line.total * 0.6;
    if (line.total === 0 || !enough) {
      throw new Error(`The recording doesn't say line ${l + 1} (${line.matched} of its ${line.total} words heard): "${lines[l].text.slice(0, 60)}"`);
    }
  });

  // lastWord[l]: the last spoken word that belongs to line l.
  const lastWord = new Array(lines.length);
  const anchors = info.map((line, l) => (line.matched > 0 ? l : null)).filter((l) => l !== null);
  const stretches = [[null, anchors[0]], ...anchors.map((l, i) => [l, anchors[i + 1] ?? null])];
  for (const [left, right] of stretches) {
    const from = left === null ? -1 : info[left].last;          // spoken words after this...
    const to = right === null ? spoken.length : info[right].first; // ...and before this
    const pieces = [];                                          // [line, words it still needs]
    if (left !== null) pieces.push([left, info[left].tail]);
    for (let l = (left === null ? 0 : left + 1); l < (right === null ? lines.length : right); l++) pieces.push([l, info[l].total]);
    if (right !== null) pieces.push([right, info[right].head]);
    const free = to - from - 1;
    const needed = pieces.reduce((sum, [, n]) => sum + n, 0);
    let at = from, owed = 0;
    for (const [l, n] of pieces) {
      owed += needed > 0 ? (n / needed) * free : 0;
      const take = Math.round(owed) - (at - from);
      at += Math.max(take, 0);
      if (l !== right) lastWord[l] = Math.min(Math.max(at, from), to - 1);
    }
  }

  const quiet = quietParts(recording, 0.1);
  const cuts = [];
  for (let l = 0; l < lines.length - 1; l++) {
    const w = lastWord[l];
    if (w === undefined || w < 0 || w + 1 >= spoken.length || (l > 0 && w <= lastWord[l - 1])) {
      throw new Error(`Couldn't tell where line ${l + 1} ends in the recording`);
    }
    const start = spoken[w].to, end = spoken[w + 1].from;
    let best = null;
    for (const q of quiet) {
      const a = Math.max(q.start, start - 0.05), b = Math.min(q.end, end + 0.05);
      if (b > a && (!best || b - a > best.end - best.start)) best = { start: a, end: b };
    }
    best ||= { start, end: Math.max(start, end) };
    cuts.push({ to: Math.min(best.start + 0.25, best.end), from: Math.max(best.end - 0.15, best.start) });
  }
  return cuts;
}

function cut(source, from, to, target) {
  const args = ["-hide_banner", "-loglevel", "error", "-y", "-i", source, "-ss", from.toFixed(3)];
  if (to !== null) args.push("-to", to.toFixed(3));
  args.push("-ac", "1", "-c:a", "libmp3lame", "-b:a", "96k", target);
  run("ffmpeg", args);
}

// The pack's entries so far: { voice: [{ file, length, text }] }.
function readPack() {
  const lua = `
    local function json(s) return '"' .. s:gsub('[%c"\\\\]', function(c)
      if c == "\\n" then return "\\\\n" end
      if c == '"' or c == "\\\\" then return "\\\\" .. c end
      return string.format("\\\\u%04x", c:byte()) end) .. '"' end
    function StoryMode_RegisterVoicePack(pack)
      for voice, lines in pairs(pack.voices) do
        for _, l in ipairs(lines) do
          print(json(voice) .. "\\t" .. json(l.file) .. "\\t" .. tostring(l.length) .. "\\t" .. json(l.text))
        end
      end
    end
    assert(loadfile(arg[1]))("StoryMode")`;
  const out = run("lua", ["-", packFile], lua);
  const voices = {};
  for (const line of out.split("\n").filter(Boolean)) {
    const [voice, file, length, text] = line.split("\t");
    (voices[JSON.parse(voice)] ||= []).push({ file: JSON.parse(file), length: Number(length), text: JSON.parse(text) });
  }
  return voices;
}

async function writePack(voices) {
  const lines = [
    "-- Recorded narration for Story Mode's journal (StoryMode's",
    "-- Code/Core/VoicePacks.lua says how it is used). Made by StoryMode's",
    "-- _Dev/tools/voice-pack.mjs; add recordings with it rather than by hand.",
    "local addonName = ...",
    "",
    "StoryMode_RegisterVoicePack({",
    '    folder = "Interface\\\\AddOns\\\\" .. addonName .. "\\\\Voices\\\\",',
    "    voices = {",
  ];
  for (const voice of Object.keys(voices).sort()) {
    lines.push(`        ${voice} = {`);
    for (const entry of voices[voice]) {
      lines.push(`            { file = "${escapeLuaString(entry.file)}", length = ${entry.length.toFixed(2)}, text = "${escapeLuaString(entry.text)}" },`);
    }
    lines.push("        },");
  }
  lines.push("    },", "})", "");
  await writeFile(packFile, lines.join("\n"));
}

async function add(dataFile, faction, voice, recording, model) {
  const lines = journalLines(dataFile, faction, sexOfVoice(voice));
  if (lines.length === 0) throw new Error(`${dataFile} has no journal lines for the ${faction}`);
  const storyFolder = lines[0].story.replace(/Data$/, "");
  const outDir = path.join(packRoot, "Voices", storyFolder);
  await mkdir(outDir, { recursive: true });

  const clips = [];
  if ((await stat(recording)).isDirectory()) {
    const files = (await readdir(recording)).filter((f) => /\.(mp3|ogg|wav)$/i.test(f))
      .sort((a, b) => a.localeCompare(b, undefined, { numeric: true }));
    if (files.length !== lines.length) {
      throw new Error(`${recording} holds ${files.length} recordings, and the journal has ${lines.length} lines`);
    }
    files.forEach((f, i) => clips.push({ source: path.join(recording, f), from: 0, to: null }));
  } else {
    const cuts = await cutsByWords(recording, lines, model);
    let from = 0;
    for (const c of cuts) {
      clips.push({ source: recording, from, to: c.to });
      from = c.from;
    }
    clips.push({ source: recording, from, to: null });
  }

  const voices = readPack();
  const entries = (voices[voice] ||= []);
  for (const [i, line] of lines.entries()) {
    const name = `${voice}_${String(i + 1).padStart(2, "0")}.mp3`;
    const target = path.join(outDir, name);
    cut(clips[i].source, clips[i].from, clips[i].to, target);
    const entry = { file: `${storyFolder}\\${name}`, length: duration(target), text: line.text };
    const existing = entries.findIndex((e) => e.text === line.text || e.file === entry.file);
    if (existing >= 0) entries[existing] = entry; else entries.push(entry);
    console.log(`${String(i + 1).padStart(2)}  ${entry.length.toFixed(2)}s  ${line.text.slice(0, 70)}`);
  }
  await writePack(voices);
  console.log(`${lines.length} lines of ${lines[0].story} for ${voice} in ${path.relative(root, outDir)}, entered in ${path.relative(root, packFile)}`);
}

const [command, ...rest] = args;
const option = (name, fallback) => {
  const i = rest.indexOf(`--${name}`);
  return i >= 0 ? rest.splice(i, 2)[1] : fallback;
};
try {
  if (command === "text") {
    const [dataFile, faction, sex] = rest;
    console.log(journalLines(dataFile, faction, sex).map((l) => l.text).join("\n\n"));
  } else if (command === "add") {
    const model = option("model", process.env.WHISPER_MODEL || DEFAULT_MODEL);
    const [dataFile, faction, voice, recording] = rest;
    await add(dataFile, faction, voice, recording, model);
  } else {
    console.error("usage: voice-pack.mjs text <story data file> <Alliance|Horde> <male|female>\n" +
      "       voice-pack.mjs add <story data file> <Alliance|Horde> <voice> <recording.mp3 | folder> [--model file] [--pack folder]");
    process.exit(1);
  }
} catch (error) {
  console.error(error.message);
  process.exit(1);
}
