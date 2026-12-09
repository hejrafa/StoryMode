-- The harness's midclick test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.
--
-- The minimap button's middle-click stops a text-to-speech reading and, the
-- next time, carries on from the sentence it stopped in.

rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
local function out(s) io.stdout:write(s .. "\n") end
local spoken, stops, utterance = {}, 0, 0
rawset(C_VoiceChat, "SpeakText", function(_, text) spoken[#spoken + 1] = text end)
rawset(C_VoiceChat, "StopSpeakingText", function() stops = stops + 1 end)
-- A line's give-up timer (10 seconds and more) would end the reading
-- here, where every timer runs at the next flush.
local after = C_Timer.After
C_Timer.After = function(delay, fn) if delay < 5 then after(delay, fn) end end
SM.SetJournalNarration(false)
local function lineEnds()
    utterance = utterance + 1
    fire("VOICE_CHAT_TTS_PLAYBACK_STARTED", utterance)
    fire("VOICE_CHAT_TTS_PLAYBACK_FINISHED", utterance)
    flushOnce()
end
local function last() return (spoken[#spoken] or ""):sub(1, 40) end
local minimap = _G.StoryModeMinimapButton
local function tooltipLine()
    local start = #trace
    minimap.__scripts.OnEnter(minimap)
    for i = start + 1, #trace do
        local line = trace[i]:match('"(Middle%-click[^"]*)"')
        if line then return line end
    end
    return "none"
end
local data
for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
local button = SM.DetailUI.sJournalEntries[1].voice
out("before any reading: tooltip " .. tooltipLine())
button.__scripts.OnClick(button, "LeftButton"); flushOnce()
lineEnds()
out(("reading, sentence %d: %s | tooltip %s"):format(#spoken, last(), tooltipLine()))
local atStop = #spoken
minimap.__scripts.OnClick(minimap, "MiddleButton"); flush()
out(("middle-click: stops %d, sentences %d, toggle %s | tooltip %s"):format(stops, #spoken, tostring(SM.GetJournalReadingToggle()), tooltipLine()))
minimap.__scripts.OnClick(minimap, "MiddleButton"); flushOnce()
out(("middle-click again: sentence %d is sentence %d again: %s | toggle %s"):format(#spoken, atStop,
    tostring(spoken[#spoken] == spoken[atStop]), tostring(SM.GetJournalReadingToggle())))
for _ = 1, 200 do
    if not SM.JournalReading.segments then break end
    lineEnds()
end
out(("read to the end: %d sentences, toggle %s | tooltip %s"):format(#spoken, tostring(SM.GetJournalReadingToggle()), tooltipLine()))
button.__scripts.OnClick(button, "LeftButton"); flushOnce()
button.__scripts.OnClick(button, "LeftButton")
out("stopped by the speaker: toggle " .. tostring(SM.GetJournalReadingToggle()))
SM.SetJournalTextToSpeech(false)
out("Text to speech off: toggle " .. tostring(SM.GetJournalReadingToggle()) .. " | tooltip " .. tooltipLine())
os.exit(0)
