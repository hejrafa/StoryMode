// What the dev tools share for reading and writing Lua strings and the
// L["key"] = "value" entries in Locales/*.lua. Keep one copy here: copies in
// the tools drifted apart and stopped agreeing on what a string says.

const luaByteDecoder = new TextDecoder("utf-8");

// The text of a Lua string literal, from what sits between its quotes.
// Decodes the escapes the files use: \n, \r, \t, \", \\ and \ddd bytes
// (a run of byte escapes is read as UTF-8, as in "\194\183" for "·").
export function unescapeLuaString(value) {
  let output = "";
  let byteRun = [];
  const flushBytes = () => {
    if (byteRun.length === 0) return;
    output += luaByteDecoder.decode(Uint8Array.from(byteRun));
    byteRun = [];
  };
  for (let index = 0; index < value.length; index += 1) {
    const char = value[index];
    if (char !== "\\") {
      flushBytes();
      output += char;
      continue;
    }
    const next = value[index + 1];
    if (next === undefined) {
      flushBytes();
      output += "\\";
      continue;
    }
    if (/\d/.test(next)) {
      let digits = next;
      index += 1;
      while (digits.length < 3 && /\d/.test(value[index + 1] || "")) {
        digits += value[index + 1];
        index += 1;
      }
      byteRun.push(Number(digits));
      continue;
    }
    flushBytes();
    index += 1;
    if (next === "n") output += "\n";
    else if (next === "r") output += "\r";
    else if (next === "t") output += "\t";
    else if (next === '"') output += '"';
    else if (next === "\\") output += "\\";
    else output += next;
  }
  flushBytes();
  return output;
}

// Text written as the inside of a double-quoted Lua string.
export function escapeLuaString(value) {
  return value
    .replace(/\\/g, "\\\\")
    .replace(/\r/g, "")
    .replace(/\n/g, "\\n")
    .replace(/"/g, '\\"');
}

export function escapeRegex(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

const LOCALE_ENTRY = /L\["((?:[^"\\]|\\.)*)"\]\s*=\s*"((?:[^"\\]|\\.)*)"/g;

// Every L["key"] = "value" entry in a locale file, in file order: its key
// and value, both decoded and as written (rawKey, rawValue), the whole entry
// as written (raw), where it starts and ends in the text, and its line.
export function extractLocaleEntryRecords(text) {
  const records = [];
  const re = new RegExp(LOCALE_ENTRY.source, "g");
  let line = 1;
  let counted = 0;
  let match;
  while ((match = re.exec(text))) {
    for (let index = counted; index < match.index; index += 1) {
      if (text.charCodeAt(index) === 10) line += 1;
    }
    counted = match.index;
    records.push({
      key: unescapeLuaString(match[1]),
      value: unescapeLuaString(match[2]),
      rawKey: match[1],
      rawValue: match[2],
      raw: match[0],
      start: match.index,
      end: re.lastIndex,
      line,
    });
  }
  return records;
}

// The locale file's entries as a Map from key to value. A key written twice
// keeps its last value, as it does in the game.
export function extractLocaleEntries(text) {
  return new Map(extractLocaleEntryRecords(text).map((record) => [record.key, record.value]));
}
