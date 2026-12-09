-- The harness's letterdone test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

local function out(s) io.stdout:write(s .. "\n") end
local spoken, utter = {}, 0
rawset(C_VoiceChat, "SpeakText", function(_, text)
    spoken[#spoken + 1] = text; utter = utter + 1
    fire("VOICE_CHAT_TTS_PLAYBACK_STARTED", utter); fire("VOICE_CHAT_TTS_PLAYBACK_FINISHED", utter)
end)
local played = {}
PlaySoundFile = function(f) played[#played + 1] = f:match("([^\\]+\\[^\\]+)$"); return true, #played end
StopSound = function() end
local allDone = os.getenv("ALL_DONE") == "1"
rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return allDone end)
if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
local function greeting()
    SM.UpdateStoryDetail(nil); flush()
    SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
    SM.ForeverWindow.ShowStartPage(true); flush()
    for _, o in ipairs(ALL_OBJECTS) do
        local j = rawget(o, "journal")
        if j and j[1] and rawget(j[1], "chapter") then return j[1].title, o end
    end
end
out("all stories finished: " .. tostring(SM.AreAllStoriesFinished()))
out("start page greeting: " .. tostring((greeting())))
for _, cmd in ipairs({ "letter done", "letter first", "letter auto" }) do
    SlashCmdList["STORYMODE"](cmd); flush()
    local g, speaker = greeting()
    out(("/sm %s: greeting %s"):format(cmd, tostring(g)))
    if cmd == "letter done" then
        spoken, played = {}, {}
        speaker.__scripts.OnClick(speaker, "LeftButton"); flush()
        out(("  %d recordings (%s), %d text-to-speech lines"):format(#played, table.concat(played, " "), #spoken))
    end
end
os.exit(0)
