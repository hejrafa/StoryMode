-- The harness's fade test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
PlaySoundFile = function() return true, 1 end
StopSound = function() end
local function out(s) io.stdout:write(s .. "\n") end
local function m() return ("%.2f"):format(tonumber(CVARS.Sound_MusicVolume)) end
local function tick(dt)
    for _, o in ipairs(ALL_OBJECTS) do
        local f = o.__scripts and o.__scripts.OnUpdate
        if f then f(o, dt) end
    end
end
local function trace(seconds)
    local t = {}
    for _ = 1, math.floor(seconds / 0.1 + 0.5) do tick(0.1); t[#t + 1] = m() end
    return table.concat(t, " ")
end
local data
for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
local button = SM.DetailUI.sJournalEntries[1].voice
out("music before: " .. m())
button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
out("reading starts, music at once: " .. m())
out("fade down (0.1s steps): " .. trace(0.8))
flush()
out("reading ends, music at once: " .. m() .. ", dialog " .. CVARS.Sound_DialogVolume)
out("fade up: " .. trace(1.4))
out("after: music " .. CVARS.Sound_MusicVolume .. ", ambience " .. CVARS.Sound_AmbienceVolume .. ", sfx " .. CVARS.Sound_SFXVolume .. ", notes " .. tostring(StoryModeDB.loweredVolumes))
-- a new reading while it fades back up turns round, down to the player's level's share
button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce(); trace(0.8)
button.__scripts.OnClick(button, "LeftButton")   -- stop
out("stopped, half way up: " .. trace(0.5))
button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
out("read again, turns round: " .. trace(0.8))
-- the player moves the music mid-fade: theirs
button.__scripts.OnClick(button, "LeftButton"); trace(0.3)
CVARS.Sound_MusicVolume = "0.7"
out("player set 0.7 mid-fade: " .. trace(1.2) .. " | ambience " .. CVARS.Sound_AmbienceVolume)
-- logout mid-fade puts everything back at once
CVARS.Sound_MusicVolume = "1"
button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce(); trace(0.8)
button.__scripts.OnClick(button, "LeftButton"); trace(0.3)
fire("PLAYER_LOGOUT")
out("logout mid-fade: music " .. CVARS.Sound_MusicVolume .. ", ambience " .. CVARS.Sound_AmbienceVolume .. ", sfx " .. CVARS.Sound_SFXVolume .. ", notes " .. tostring(StoryModeDB.loweredVolumes))
out("after logout: " .. trace(0.5))
os.exit(0)
