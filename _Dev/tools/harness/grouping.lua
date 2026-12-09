-- The harness's grouping test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
local played, spoken = 0, 0
PlaySoundFile = function() played = played + 1; return true, played end
StopSound = function() end
rawset(C_VoiceChat, "SpeakText", function() spoken = spoken + 1 end)
local function out(s) io.stdout:write(s .. "\n") end
local data
for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
local LABELS = { "Quest cards", "Narration", "Voices", "Volume", "Turn other sounds down", "Stop on leaving", "Text to speech", "Voice", "Minimap button" }
local function startPage()
    SM.UpdateStoryDetail(nil); flush()
    SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
end
local function rowOf(label)
    for _, o in ipairs(ALL_OBJECTS) do
        if o.__text == label and o.__kind == "FontString" then
            local p = o.__parent
            if p and rawget(p, "def") then return p, o end
        end
    end
end
local function describe()
    local parts = {}
    for _, label in ipairs(LABELS) do
        local row = rowOf(label)
        if row then
            local level = row.def.indent or 0
            parts[#parts + 1] = string.rep("  ", level) .. (level > 0 and "└ " or "") .. label .. (row.__shown and "" or " (hidden)")
        end
    end
    return table.concat(parts, " | ")
end
local function speakers()
    SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
    local entry = SM.DetailUI.sJournalEntries[1]
    local shown = entry and entry.voice and entry.voice.__shown or false
    played, spoken = 0, 0
    if shown then entry.voice.__scripts.OnClick(entry.voice, "LeftButton"); flush() end
    return ("speakers %s, %d recordings, %d text-to-speech lines"):format(shown and "shown" or "hidden", played, spoken)
end
startPage()
out("start page:            " .. describe())
out("journal:               " .. speakers())
startPage()
local access = rowOf("Text to speech")
access.__scripts.OnClick(access); flush()
out("accessibility off:     " .. describe())
out("journal:               " .. speakers())
startPage(); access.__scripts.OnClick(access); flush()
local narration = rowOf("Narration")
narration.__scripts.OnClick(narration); flush()
out("narration off:         " .. describe())
out("journal:               " .. speakers())
os.exit(0)
