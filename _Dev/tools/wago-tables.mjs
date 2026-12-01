// The game's client database tables (QuestV2, Map, AreaTable...) as
// wago.tools serves them, for the tools that read WoW Forever's and Classic
// Era's own data. A table is fetched once per build and language and kept
// as served in .forever-scan-cache: <Table>-<build>.csv in English,
// <Table>-<build>-<locale>.csv in another language.
// _Dev/tools/authoring/place-names.py keeps its area tables the same way,
// so the two share them.

import { existsSync } from "node:fs";
import { mkdir, readFile, writeFile } from "node:fs/promises";
import path from "node:path";

async function fetchText(url) {
  const response = await fetch(url, { headers: { "User-Agent": "Mozilla/5.0" }, signal: AbortSignal.timeout(120000) });
  if (!response.ok) throw new Error(`${url}: HTTP ${response.status}`);
  return response.text();
}

// The builds wago.tools has for each client, newest first:
// { wowf: [{ version }], wow_classic_era: [...], ... }.
export async function wagoBuilds() {
  return JSON.parse(await fetchText("https://wago.tools/api/builds"));
}

export function wagoTableFile(root, table, build, locale = "enUS") {
  const suffix = locale === "enUS" ? "" : `-${locale}`;
  return path.join(root, ".forever-scan-cache", `${table}-${build}${suffix}.csv`);
}

// A table's CSV text, from the cache or else from wago.tools.
export async function wagoTableText(root, table, build, locale = "enUS") {
  if (!build) throw new Error(`No build given for ${table}.`);
  const file = wagoTableFile(root, table, build, locale);
  if (existsSync(file)) return readFile(file, "utf8");
  const query = locale === "enUS" ? "" : `&locale=${locale}`;
  const text = await fetchText(`https://wago.tools/db2/${table}/csv?build=${build}${query}`);
  await mkdir(path.dirname(file), { recursive: true });
  await writeFile(file, text);
  return text;
}

// CSV rows as { column: value }. Quoted fields may hold commas, doubled
// quotes and line breaks.
export function parseCsv(text) {
  const rows = [];
  let row = [], field = "", quoted = false;
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (quoted) {
      if (c === '"') { if (text[i + 1] === '"') { field += '"'; i++; } else quoted = false; } else field += c;
    } else if (c === '"') quoted = true;
    else if (c === ",") { row.push(field); field = ""; }
    else if (c === "\n") { row.push(field); rows.push(row); row = []; field = ""; }
    else if (c !== "\r") field += c;
  }
  if (field || row.length) { row.push(field); rows.push(row); }
  const [header = [], ...body] = rows;
  return body.map((r) => Object.fromEntries(header.map((k, i) => [k, r[i]])));
}

export async function wagoTable(root, table, build, locale = "enUS") {
  return parseCsv(await wagoTableText(root, table, build, locale));
}
