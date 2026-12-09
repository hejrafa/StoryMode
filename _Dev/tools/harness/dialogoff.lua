-- The harness's dialogoff test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
local function out(s) io.stdout:write(s .. "\n") end
local played, stopped, spoken = {}, 0, {}
PlaySoundFile = function(file, channel)
    if CVARS.Sound_EnableDialog == "0" then return false end
    played[#played + 1] = file:match("_(%d+)%.mp3$"); return true, #played
end
StopSound = function() stopped = stopped + 1 end
rawset(C_VoiceChat, "SpeakText", function(_, text) spoken[#spoken + 1] = text end)
local data
for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == "The Shady Rest Inn" then data = d end end
if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
local button = SM.DetailUI.sJournalEntries[1].voice
CVARS.Sound_EnableDialog = os.getenv("OFF_AT_START") and "0" or "1"
button.__scripts.OnClick(button, "LeftButton"); flushOnce()
if os.getenv("BETWEEN") then flushOnce() end
out("playing: clips " .. table.concat(played, ","))
CVARS.Sound_EnableDialog = "0"          -- Spoken mutes Dialog for its quest voice
for _ = 1, 20 do flushOnce() end
out("dialog off: clips " .. table.concat(played, ",") .. " | stopped " .. stopped .. " | text-to-speech lines " .. #spoken)
CVARS.Sound_EnableDialog = "1"          -- Spoken's line ends
flush()
out("dialog back, reading done: clips " .. table.concat(played, ",") .. " | text-to-speech lines " .. #spoken)
os.exit(0)
