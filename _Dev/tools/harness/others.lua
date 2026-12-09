-- The harness's others test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
PlaySoundFile = function() return true, 1 end
StopSound = function() end
local function out(s) io.stdout:write(s .. "\n") end
local function vols() return ("music %s, ambience %s, sfx %s, dialog %s"):format(CVARS.Sound_MusicVolume, CVARS.Sound_AmbienceVolume, CVARS.Sound_SFXVolume, CVARS.Sound_DialogVolume) end
local data
for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
local button = SM.DetailUI.sJournalEntries[1].voice
out("before:          " .. vols())
button.__scripts.OnClick(button, "LeftButton")
out("reading starts:  " .. vols())
flushOnce(); flushOnce()
out("while reading:   " .. vols())
flush()
out("after reading:   " .. vols())
-- switched off mid-reading, the other sounds come back at once
button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
SM.SetJournalLowerOthers(false)
out("turned off now:  " .. vols())
flush()
-- off: nothing changes
button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
out("off, reading:    " .. vols())
flush(); SM.SetJournalLowerOthers(true)
-- logout mid-reading puts them back
button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
fire("PLAYER_LOGOUT")
out("logout mid-read: " .. vols())
button.__scripts.OnClick(button, "LeftButton"); flush()
-- leftovers from a crash: the new list and the older Dialog-only one
CVARS.Sound_MusicVolume = "0.3"; CVARS.Sound_DialogVolume = "0.4"
StoryModeDB.loweredVolumes = { Sound_MusicVolume = { original = 1, applied = 0.3 } }
StoryModeDB.loweredDialogVolume = { original = 0.8, applied = 0.4 }
fire("PLAYER_LOGIN")
out("leftovers:       " .. vols() .. " | notes left " .. tostring(StoryModeDB.loweredVolumes) .. ", " .. tostring(StoryModeDB.loweredDialogVolume))
os.exit(0)
