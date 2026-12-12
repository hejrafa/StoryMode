-- Prints a story's journal lines in the order the journal reads them aloud,
-- one JSON object per line: each chapter's title, then its entry a line at a
-- time, with the lines of its optional quests where the journal puts them
-- (Code/UI/JournalTab.lua). Every chapter and quest for the faction is in,
-- whichever client it belongs to, and a chapter's WoW Forever entry
-- (foreverText) follows its usual one when it reads differently. So do the
-- entries for each path a story splits into (recapByPath).
--
--   lua _Dev/tools/journal-lines.lua <story data file> <Alliance|Horde> <male|female>
local file, faction, sex = ...
assert(file and (faction == "Alliance" or faction == "Horde") and (sex == "male" or sex == "female"),
    "usage: lua journal-lines.lua <story data file> <Alliance|Horde> <male|female>")

local SM = setmetatable({}, { __index = function() return function() end end })
assert(loadfile(file))("StoryMode", SM)
local key, story
for k, v in pairs(SM) do
    if type(v) == "table" and type(v.chapters) == "table" then key, story = k, v end
end
assert(story, "no story table in " .. file)

-- As Compatibility.lua's ApplyGenderTokens, for the voice's sex.
local function GenderTokens(text)
    return (text:gsub("%$[Gg]([^:;]*):([^;]*);", function(maleForm, femaleForm)
        return sex == "female" and femaleForm or maleForm
    end))
end

-- As ReadAloud.lua's SpeechText.
local function SpeechText(text)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    text = text:gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|H.-|h(.-)|h", "%1")
    text = text:gsub("|n", " "):gsub("[<>]", ""):gsub("%s+", " ")
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function Paragraphs(text)
    local out = {}
    for paragraph in (text .. "\n\n"):gmatch("(.-)\n\n") do
        if paragraph:find("%S") then out[#out + 1] = paragraph end
    end
    return out
end

local function ForPlayer(t) return t.faction == nil or t.faction == faction end

local function Json(s)
    return '"' .. s:gsub('[%c"\\]', function(c)
        if c == "\n" then return "\\n" end
        if c == '"' or c == "\\" then return "\\" .. c end
        return string.format("\\u%04x", c:byte())
    end) .. '"'
end

local seen = {}
local function Emit(chapter, kind, text)
    text = SpeechText(text)
    if text == "" or seen[text] then return end
    seen[text] = true
    print(("{\"story\":%s,\"chapter\":%s,\"kind\":%s,\"text\":%s}"):format(Json(key), Json(chapter), Json(kind), Json(text)))
end

-- A chapter's entry with every optional quest's lines in place, as
-- JournalTab.lua's GetJournalRecap builds it once they are all done.
local function EmitEntry(ch, recap)
    local paragraphs = Paragraphs(GenderTokens(recap))
    for p = 0, #paragraphs do
        if p > 0 then
            for line in paragraphs[p]:gmatch("[^\n]+") do Emit(ch.chapter, "line", line) end
        end
        for _, q in ipairs(ch.quests or {}) do
            if q.recap and ForPlayer(q) and math.min(q.recapAfter or #paragraphs, #paragraphs) == p then
                for _, paragraph in ipairs(Paragraphs(GenderTokens(q.recap))) do
                    for line in paragraph:gmatch("[^\n]+") do Emit(ch.chapter, "line", line) end
                end
            end
        end
    end
end

for _, ch in ipairs(story.chapters) do
    if ForPlayer(ch) then
        local recap = ch["recap" .. faction] or ch.recap
        if recap then
            Emit(ch.chapter, "title", ch.chapter)
            EmitEntry(ch, recap)
        end
        local forever = type(ch.foreverText) == "table" and (ch.foreverText["recap" .. faction] or ch.foreverText.recap)
        if forever and forever ~= recap then
            if not recap then Emit(ch.chapter, "title", ch.chapter) end
            EmitEntry(ch, forever)
        end
        local paths = {}
        for path in pairs(ch.recapByPath or {}) do paths[#paths + 1] = path end
        table.sort(paths)
        for _, path in ipairs(paths) do
            if not recap then Emit(ch.chapter, "title", ch.chapter) end
            EmitEntry(ch, ch.recapByPath[path])
        end
    end
end
