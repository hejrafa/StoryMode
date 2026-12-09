-- The harness's letter test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

local function out(s) io.stdout:write(s .. "\n") end
local spoken, stops, utter, hold = {}, 0, 0, false
rawset(C_VoiceChat, "SpeakText", function(_, text)
    spoken[#spoken + 1] = text
    utter = utter + 1
    if not hold then fire("VOICE_CHAT_TTS_PLAYBACK_STARTED", utter); fire("VOICE_CHAT_TTS_PLAYBACK_FINISHED", utter) end
end)
rawset(C_VoiceChat, "StopSpeakingText", function() stops = stops + 1 end)
local played = {}
PlaySoundFile = function(f) played[#played + 1] = f; return true, #played end
StopSound = function() stops = stops + 1 end
local function startPage()
    SM.UpdateStoryDetail(nil); flush()
    SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
    SM.ForeverWindow.ShowStartPage(true); flush()
end
local function speaker()
    for _, o in ipairs(ALL_OBJECTS) do
        local j = rawget(o, "journal")
        if j and j[1] and j[1].recap and j[1].recap:find("^First page") then return o end
    end
end
local function rowOf(label)
    for _, o in ipairs(ALL_OBJECTS) do
        if o.__text == label and o.__kind == "FontString" and o.__parent and rawget(o.__parent, "def") then return o.__parent end
    end
end
startPage()
local b = speaker()
out("speaker: " .. (b and (b.__shown and "shown" or "hidden") or "none"))
b.__scripts.OnClick(b, "LeftButton"); flush()
out(("played %d recordings:"):format(#played))
for i, f in ipairs(played) do out("  " .. f) end
out(("read %d lines:"):format(#spoken))
for i, t in ipairs(spoken) do out(("  %d. %s"):format(i, t:sub(1, 70))) end
-- turning to the settings page keeps reading; closing the start page stops it
spoken, played, hold = {}, {}, true
if os.getenv("EXTRA_TOC") then SM.SetJournalTextToSpeech(true) end
b.__scripts.OnClick(b, "LeftButton"); flushOnce()
out("reading: " .. tostring(spoken[1]) .. ", stops so far " .. stops .. ", keepReading " .. tostring(b.keepReading and b.keepReading()))
local first, home = b.__parent, b.__parent.__parent
b.__shown = false; b.__scripts.OnHide(b)
out("settings page: stops " .. stops)
home.__shown = false; home.__scripts.OnHide(home)
out("start page closed: stops " .. stops)
home.__shown, b.__shown = true, true
-- Narration off (the row) hides it, on shows it; text to speech off hides it
hold = false
local narration = rowOf("Narration")
narration.__scripts.OnClick(narration); flush()
out("narration off: " .. (b.__shown and "shown" or "hidden"))
narration.__scripts.OnClick(narration); flush()
out("narration on: " .. (b.__shown and "shown" or "hidden"))
SM.SetJournalTextToSpeech(false); startPage()
out("text to speech off: " .. (b.__shown and "shown" or "hidden"))
os.exit(0)
