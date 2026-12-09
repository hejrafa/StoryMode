-- The harness's sections test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
rawset(C_TTSSettings, "GetSpeechVolume", function() return 100 end)
local played, ttsVolumes, dialogDuring, musicDuring = 0, {}, {}, {}
PlaySoundFile = function() played = played + 1; dialogDuring[#dialogDuring + 1] = CVARS.Sound_DialogVolume; musicDuring[#musicDuring + 1] = CVARS.Sound_MusicVolume; return true, played end
StopSound = function() end
rawset(C_VoiceChat, "SpeakText", function(_, _, _, volume) ttsVolumes[#ttsVolumes + 1] = volume; musicDuring[#musicDuring + 1] = CVARS.Sound_MusicVolume end)
local function out(s) io.stdout:write(s .. "\n") end
local data
for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
local N, S = SM.JOURNAL_NARRATION, SM.JOURNAL_SPEECH
local function startPage()
    SM.UpdateStoryDetail(nil); flush()
    SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
end
local function rows()
    local list = {}
    for _, o in ipairs(ALL_OBJECTS) do if rawget(o, "def") then list[#list + 1] = o end end
    return list
end
local function describe()
    local parts, h = {}, nil
    for _, row in ipairs(rows()) do
        if row.__shown then
            local level = row.def.indent or 0
            parts[#parts + 1] = string.rep("  ", level) .. (level > 0 and "└ " or "") .. SM.L[row.def.label]
            h = row.__h
        end
    end
    return table.concat(parts, " | ") .. ("   [%d rows, row height %s]"):format(#parts, tostring(h))
end
local function rowAt(n)
    local i = 0
    for _, row in ipairs(rows()) do if row.__shown then i = i + 1; if i == n then return row end end end
end
local function speakers()
    SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
    local entry = SM.DetailUI.sJournalEntries[1]
    local shown = entry and entry.voice and entry.voice.__shown or false
    played, ttsVolumes, dialogDuring, musicDuring = 0, {}, {}, {}
    if shown then entry.voice.__scripts.OnClick(entry.voice, "LeftButton"); flush() end
    return ("speakers %s, %d recordings, %d tts lines"):format(shown and "shown" or "hidden", played, #ttsVolumes), entry and entry.voice
end
startPage()
out("start page:      " .. describe())
out("journal:         " .. (speakers()))
if SM.HasVoicePacks() then
    -- each section's switch
    SM.SetJournalTextToSpeech(false)
    startPage(); out("tts off:         " .. describe()); out("journal:         " .. (speakers()))
    SM.SetJournalTextToSpeech(true); SM.SetJournalNarration(false)
    startPage(); out("narration off:   " .. describe()); out("journal:         " .. (speakers()))
    SM.SetJournalNarration(true)
    -- volumes: Narration 50% on the Dialog channel, Text to speech 30%
    SM.SetJournalVolume(N, 0.5); SM.SetJournalVolume(S, 0.3)
    speakers()
    out(("volumes:         dialog while recordings play %s, tts volumes %s, dialog after %s"):format(dialogDuring[1], table.concat(ttsVolumes, ","), CVARS.Sound_DialogVolume))
    SM.SetJournalVolume(N, 1); SM.SetJournalVolume(S, 1)
    -- Turn other sounds down: a reading with recordings follows Narration's
    SM.SetJournalLowerOthers(N, false); SM.SetJournalLowerOthers(S, true)
    local function musicWhileReading()
        SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
        local b = SM.DetailUI.sJournalEntries[1].voice
        b.__scripts.OnClick(b, "LeftButton"); flushOnce(); flushOnce()
        for _ = 1, 10 do
            for _, o in ipairs(ALL_OBJECTS) do
                local f = o.__scripts and o.__scripts.OnUpdate
                if f then f(o, 0.1) end
            end
        end
        local m = CVARS.Sound_MusicVolume
        b.__scripts.OnClick(b, "LeftButton"); flush()
        return m .. " (after " .. CVARS.Sound_MusicVolume .. ")"
    end
    out("lower: N off S on, narration reading -> music while reading " .. musicWhileReading())
    SM.SetJournalLowerOthers(N, true); SM.SetJournalLowerOthers(S, false)
    out("lower: N on S off, narration reading -> music while reading " .. musicWhileReading())
    SM.SetJournalLowerOthers(S, true)
    -- Stop on leaving: Narration's for a reading with recordings
    for _, case in ipairs({ { true, false }, { false, true } }) do
        SM.SetJournalStopOnLeaving(N, case[1]); SM.SetJournalStopOnLeaving(S, case[2])
        SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
        local button = SM.DetailUI.sJournalEntries[1].voice
        played = 0
        button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
        local before = played
        button.__shown = false; button.__scripts.OnHide(button); flush()
        out(("stop on leaving N %s S %s: %d clip(s) before leaving, %d in all"):format(tostring(case[1]), tostring(case[2]), before, played))
        button.__shown = true
        if played > before then button.__scripts.OnClick(button, "LeftButton"); flush() end
    end
    SM.SetJournalStopOnLeaving(N, true); SM.SetJournalStopOnLeaving(S, true)
else
    SM.SetJournalVolume(S, 0.3)
    speakers(); out("tts volume 30%:  tts volumes " .. table.concat(ttsVolumes, ","))
    SM.SetJournalVolume(S, 1)
    startPage()
    local tts = rowAt(3)
    tts.__scripts.OnClick(tts); flush()
    out("tts clicked off: " .. describe())
    out("journal:         " .. (speakers()))
    startPage(); tts.__scripts.OnClick(tts); flush()
end
-- the speaker's right-click menu
local menu = {}
local function node(prefix)
    return setmetatable({}, { __index = function(_, k) return function(_, text) menu[#menu + 1] = prefix .. k .. ":" .. tostring(text); return node(prefix .. "  ") end end })
end
rawset(MenuUtil, "CreateContextMenu", function(owner, build) build(owner, node("")) end)
local _, button = speakers(); button.__scripts.OnClick(button, "LeftButton"); flush()
button.__scripts.OnClick(button, "RightButton")
local kept = {}
for _, m in ipairs(menu) do if not m:match("^%s+%s+CreateRadio") or m:match("Automatic") or m:match("Character") or m:match("Undead") then kept[#kept + 1] = m end end
out("menu:\n  " .. table.concat(kept, "\n  "))
-- the old single switch, off, turns both off
StoryModeDB.journalReadAloudOff = true
StoryModeDB.journalNarrationOff, StoryModeDB.journalTextToSpeechOff = nil, nil
SM.ApplySavedVariableDefaults()
out(("migration: narration %s, tts %s, old key %s"):format(tostring(SM.GetJournalNarration()), tostring(SM.GetJournalTextToSpeech()), tostring(StoryModeDB.journalReadAloudOff)))
os.exit(0)
