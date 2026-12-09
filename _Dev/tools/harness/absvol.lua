-- The harness's absvol test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
local during = {}
PlaySoundFile = function() during[#during + 1] = CVARS.Sound_DialogVolume; return true, 1 end
StopSound = function() end
local tts = {}
rawset(C_VoiceChat, "SpeakText", function(_, _, _, volume) tts[#tts + 1] = volume end)
rawset(C_TTSSettings, "GetSpeechVolume", function() return 55 end)
CVARS.Sound_DialogVolume = "0.6"
local function out(s) io.stdout:write(s .. "\n") end
local data
for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
local button = SM.DetailUI.sJournalEntries[1].voice
for _, volume in ipairs({ 1, 0.5 }) do
    SM.SetJournalVolume(volume); during, tts = {}, {}
    button.__scripts.OnClick(button, "LeftButton"); flush()
    out(("Volume %d%%, game Dialog 0.6: Dialog while a recording plays %s, after %s | text-to-speech volume %s (game speech volume 55)")
        :format(volume * 100, tostring(during[1]), CVARS.Sound_DialogVolume, tostring(tts[1])))
end
os.exit(0)
