// Recorded journal narration for a voice pack, an addon of its own beside
// Story Mode: StoryMode_Voices_enUS unless --pack names another folder
// (Code/Core/VoicePacks.lua says how the journal uses it).
//
// A pack records the story only: each paragraph of the journal, in its own
// file. Chapter titles are never recorded (the journal leaves them out when
// it plays recordings), and recordings are never cut: one recording of
// several paragraphs is refused.
//
// In place of a story data file, "letter" is the WoW Forever start page's
// letter (Locales/enUS.lua): its greeting, each paragraph and its closing,
// a file each, kept in Voices/Letter. "letter-done" is the one it shows
// once every story is done, kept in Voices/LetterDone. The faction doesn't
// matter there.
//
//   node _Dev/tools/voice-pack.mjs text <story data file|letter|letter-done> <Alliance|Horde> <male|female>
//     Prints the story's paragraphs to record, in reading order, a blank line
//     between them. Record each one as a file of its own.
//
//   node _Dev/tools/voice-pack.mjs add <story data file|letter|letter-done> <Alliance|Horde> <voice> <folder> [--model file] [--pack folder]
//     Enters a folder of recordings, one per paragraph in name order, as
//     <pack>/Voices/<Story>/<voice>_NN.mp3 in <pack>/VoicePack.lua, in place of
//     that voice's earlier recordings of the story. voice is the race file and
//     sex the game reports: Scourge_male, Human_female, ... Each gets 0.15s
//     of silence in front (an MP3 keeps its own frames; other files become
//     MP3s). With whisper.cpp (whisper-cli) and
//     its model (--model, $WHISPER_MODEL or
//     ~/.cache/whisper.cpp/ggml-large-v3-turbo.bin), each file must say its
//     own paragraph, so files in the wrong order are refused.
//
// Run it from the addon folder. Needs lua, ffmpeg and ffprobe.
import { spawnSync } from "node:child_process";
import { mkdir, mkdtemp, readFile, readdir, rm, stat, unlink, writeFile } from "node:fs/promises";
import { existsSync } from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { escapeLuaString, extractLocaleEntries } from "./locale-utils.mjs";

const root = process.cwd();
const args = process.argv.slice(2);
const packAt = args.indexOf("--pack");
const packRoot = path.resolve(packAt >= 0 ? args.splice(packAt, 2)[1] : path.join(root, "..", "StoryMode_Voices_enUS"));
const packFile = path.join(packRoot, "VoicePack.lua");
const toolDir = path.dirname(fileURLToPath(import.meta.url));
const DEFAULT_MODEL = path.join(os.homedir(), ".cache", "whisper.cpp", "ggml-large-v3-turbo.bin");

// A command's output. stdoutOnly leaves out what it logs on stderr: whisper's
// transcript doesn't end in a line break, so its last word would run into
// the log that follows and stop matching.
function run(command, commandArgs, input, stdoutOnly) {
  const result = spawnSync(command, commandArgs, { encoding: "utf8", input, maxBuffer: 64 * 1024 * 1024 });
  if (result.error) throw new Error(`${command}: ${result.error.message}`);
  if (result.status !== 0) throw new Error(`${command} ${commandArgs.join(" ")} failed:\n${result.stderr || result.stdout}`);
  return stdoutOnly ? result.stdout : result.stdout + result.stderr;
}

// The start page's letter as it reads aloud (ForeverStartPage.lua gives it to
// the journal's voice as one chapter): the greeting, then each paragraph of
// the letter and its closing. done: the letter for when every story is done.
async function letterLines(done) {
  const locale = extractLocaleEntries(await readFile(path.join(root, "Locales", "enUS.lua"), "utf8"));
  const key = done ? "Welcome Letter Done" : "Welcome Letter";
  const parts = [locale.get(`${key} Greeting`), ...(locale.get(key) || "").split("\n\n"), locale.get(`${key} Closing`)];
  if (parts.some((part) => !part || /\$[gG]/.test(part))) {
    throw new Error("Locales/enUS.lua: the letter is missing a part, or has gendered words a single recording can't say");
  }
  const story = done ? "LetterDoneData" : "LetterData";
  return parts.map((text) => ({ story, kind: "line", text: text.replace(/\s+/g, " ").trim() }));
}

// The story's paragraphs as the journal reads them, without chapter titles.
function storyLines(dataFile, faction, sex) {
  if (dataFile === "letter" || dataFile === "letter-done") return letterLines(dataFile === "letter-done");
  const out = run("lua", [path.join(toolDir, "journal-lines.lua"), dataFile, faction, sex]);
  return out.split("\n").filter(Boolean).map((line) => JSON.parse(line)).filter((line) => line.kind === "line");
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

// Words as the check compares them: lower case, letters and digits.
function words(text) {
  return text.toLowerCase().replace(/['’]/g, "").split(/[^a-z0-9]+/).filter(Boolean);
}

// The share of a paragraph's words a recording says, in order.
function sharedShare(text, spoken) {
  const n = text.length, m = spoken.length;
  if (n === 0) return 0;
  let previous = new Uint16Array(m + 1);
  for (let i = n - 1; i >= 0; i--) {
    const current = new Uint16Array(m + 1);
    for (let j = m - 1; j >= 0; j--) {
      current[j] = text[i] === spoken[j] ? previous[j + 1] + 1 : Math.max(previous[j], current[j + 1]);
    }
    previous = current;
  }
  return previous[0] / n;
}

// What a recording says, by whisper.cpp, or null without it.
async function transcript(file, model) {
  if (!existsSync(model) || spawnSync("whisper-cli", ["--help"]).error) return null;
  const dir = await mkdtemp(path.join(os.tmpdir(), "voice-pack-"));
  try {
    const wav = path.join(dir, "line.wav");
    run("ffmpeg", ["-hide_banner", "-loglevel", "error", "-y", "-i", file, "-ar", "16000", "-ac", "1", "-c:a", "pcm_s16le", wav]);
    return run("whisper-cli", ["-m", model, "-f", wav, "-l", "en", "-np", "-nt"], undefined, true);
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
}

// The recording with a moment of silence in front, so its first word never
// starts on the file's first sample. An MP3 keeps its own frames: silence
// in the same format is joined in front, frame by frame, with nothing cut or
// encoded again. Other files are encoded to MP3 with the silence added.
const LEAD_IN = 0.15;
async function withLeadIn(source, target) {
  if (!/\.mp3$/i.test(source)) {
    run("ffmpeg", ["-hide_banner", "-loglevel", "error", "-y", "-i", source, "-af", `adelay=${LEAD_IN * 1000}:all=1`,
      "-c:a", "libmp3lame", "-b:a", "128k", target]);
    return;
  }
  const [rate, channels, bitRate] = run("ffprobe", ["-v", "error", "-select_streams", "a:0",
    "-show_entries", "stream=sample_rate,channels,bit_rate", "-of", "csv=p=0", source]).trim().split(",").map(Number);
  const dir = await mkdtemp(path.join(os.tmpdir(), "voice-pack-"));
  try {
    const silence = path.join(dir, "silence.mp3");
    run("ffmpeg", ["-hide_banner", "-loglevel", "error", "-y", "-f", "lavfi", "-i", `anullsrc=r=${rate}:cl=${channels === 1 ? "mono" : "stereo"}`,
      "-t", String(LEAD_IN), "-c:a", "libmp3lame", "-b:a", String(bitRate || 128000), silence]);
    const list = path.join(dir, "list.txt");
    await writeFile(list, `file '${silence.replace(/'/g, "'\\''")}'\nfile '${path.resolve(source).replace(/'/g, "'\\''")}'\n`);
    run("ffmpeg", ["-hide_banner", "-loglevel", "error", "-y", "-f", "concat", "-safe", "0", "-i", list, "-c", "copy", target]);
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
}

// The pack's entries so far: { voice: [{ file, length, text }] }.
function readPack() {
  if (!existsSync(packFile)) return {};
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
    if (voices[voice].length === 0) continue;
    lines.push(`        ${voice} = {`);
    for (const entry of voices[voice]) {
      lines.push(`            { file = "${escapeLuaString(entry.file)}", length = ${entry.length.toFixed(2)}, text = "${escapeLuaString(entry.text)}" },`);
    }
    lines.push("        },");
  }
  lines.push("    },", "})", "");
  await writeFile(packFile, lines.join("\n"));
}

async function add(dataFile, faction, voice, folder, model) {
  const lines = await storyLines(dataFile, faction, sexOfVoice(voice));
  if (lines.length === 0) throw new Error(`${dataFile} has no journal paragraphs for the ${faction}`);
  if (!(await stat(folder)).isDirectory()) {
    throw new Error(`${folder} is one file. Record each paragraph as a file of its own and pass their folder; recordings are never cut.`);
  }
  const files = (await readdir(folder)).filter((f) => /\.(mp3|ogg|wav|flac)$/i.test(f))
    .sort((a, b) => a.localeCompare(b, undefined, { numeric: true }))
    .map((f) => path.join(folder, f));
  if (files.length !== lines.length) {
    throw new Error(`${folder} holds ${files.length} recordings, and the journal has ${lines.length} paragraphs`);
  }

  // Each file says its own paragraph.
  for (const [i, file] of files.entries()) {
    const heard = await transcript(file, model);
    if (heard === null) { console.log("whisper-cli or its model is missing: recordings not checked against their paragraphs"); break; }
    const share = sharedShare(words(lines[i].text), words(heard));
    if (share < 0.7) {
      throw new Error(`${path.basename(file)} doesn't say paragraph ${i + 1} (${Math.round(share * 100)}% of its words heard): "${lines[i].text.slice(0, 60)}"; heard "${heard.trim().slice(0, 80)}"`);
    }
  }

  const storyFolder = lines[0].story.replace(/Data$/, "");
  const outDir = path.join(packRoot, "Voices", storyFolder);
  await mkdir(outDir, { recursive: true });
  const prefix = `${voice}_`;
  for (const old of await readdir(outDir)) {
    if (old.startsWith(prefix)) await unlink(path.join(outDir, old));
  }
  const voices = readPack();
  const entries = (voices[voice] ||= []).filter((e) => !e.file.startsWith(`${storyFolder}\\${prefix}`));
  voices[voice] = entries;

  for (const [i, line] of lines.entries()) {
    const name = `${prefix}${String(i + 1).padStart(2, "0")}.mp3`;
    const target = path.join(outDir, name);
    await withLeadIn(files[i], target);
    const entry = { file: `${storyFolder}\\${name}`, length: duration(target), text: line.text };
    entries.push(entry);
    console.log(`${String(i + 1).padStart(2)}  ${entry.length.toFixed(2)}s  ${line.text.slice(0, 70)}`);
  }
  await writePack(voices);
  console.log(`${lines.length} paragraphs of ${lines[0].story} for ${voice} in ${path.relative(root, outDir)}, entered in ${path.relative(root, packFile)}`);
}

const [command, ...rest] = args;
const option = (name, fallback) => {
  const i = rest.indexOf(`--${name}`);
  return i >= 0 ? rest.splice(i, 2)[1] : fallback;
};
try {
  if (command === "text") {
    const [dataFile, faction, sex] = rest;
    console.log((await storyLines(dataFile, faction, sex)).map((l) => l.text).join("\n\n"));
  } else if (command === "add") {
    const model = option("model", process.env.WHISPER_MODEL || DEFAULT_MODEL);
    const [dataFile, faction, voice, folder] = rest;
    await add(dataFile, faction, voice, folder, model);
  } else {
    console.error("usage: voice-pack.mjs text <story data file|letter|letter-done> <Alliance|Horde> <male|female>\n" +
      "       voice-pack.mjs add <story data file|letter|letter-done> <Alliance|Horde> <voice> <folder> [--model file] [--pack folder]");
    process.exit(1);
  }
} catch (error) {
  console.error(error.message);
  process.exit(1);
}
