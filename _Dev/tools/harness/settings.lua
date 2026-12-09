-- The harness's settings test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
rawset(C_TTSSettings, "GetSpeechVolume", function() return 100 end)
local played, ttsVolumes, dialogDuring = 0, {}, {}
PlaySoundFile = function() played = played + 1; dialogDuring[#dialogDuring + 1] = CVARS.Sound_DialogVolume; return true, played end
StopSound = function() end
rawset(C_VoiceChat, "SpeakText", function(_, _, _, volume) ttsVolumes[#ttsVolumes + 1] = volume end)
local data
for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
local button = SM.DetailUI.sJournalEntries[1].voice
local function out(s) io.stdout:write(s .. "\n") end

-- Volume 50%: recordings lower the Dialog channel, then it comes back
SM.SetJournalVolume(0.5)
button.__scripts.OnClick(button, "LeftButton"); flush()
out(("volume 50%%: %d clips, dialog volume while playing %s, after %s, tts volumes %s"):format(played, tostring(dialogDuring[1]), CVARS.Sound_DialogVolume, table.concat(ttsVolumes, ",")))

-- a leftover from a session that ended mid-reading is put back at login
CVARS.Sound_DialogVolume = "0.4"; StoryModeDB.loweredDialogVolume = { original = 0.8, applied = 0.4 }
fire("PLAYER_LOGIN")
out("leftover at login: dialog volume " .. CVARS.Sound_DialogVolume .. ", note kept: " .. tostring(StoryModeDB.loweredDialogVolume ~= nil))
-- a player who moved it meanwhile keeps their value
CVARS.Sound_DialogVolume = "0.9"; StoryModeDB.loweredDialogVolume = { original = 0.8, applied = 0.4 }
fire("PLAYER_LOGIN")
out("moved by the player: dialog volume " .. CVARS.Sound_DialogVolume)
CVARS.Sound_DialogVolume = "0.8"

-- logout mid-reading puts it back
played = 0
button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
local lowered = CVARS.Sound_DialogVolume
fire("PLAYER_LOGOUT")
out("logout mid-reading: lowered " .. lowered .. ", after logout " .. CVARS.Sound_DialogVolume)
button.__scripts.OnClick(button, "LeftButton"); flush()   -- stop it
SM.SetJournalVolume(1)

-- Stop on leaving: on stops when the journal goes away, off carries on
for _, on in ipairs({ true, false }) do
    SM.SetJournalStopOnLeaving(on)
    played = 0
    button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
    local before = played
    button.__shown = false; button.__scripts.OnHide(button)
    flush()
    out(("stop on leaving %s: %d clip(s) before leaving, %d in all"):format(on and "on" or "off", before, played))
    if not on then button.__shown = true; button.__scripts.OnClick(button, "LeftButton"); flush() end
end
SM.SetJournalStopOnLeaving(true)

-- the right-click menu
local menu = {}
local function node(prefix)
    return setmetatable({}, { __index = function(_, k) return function(_, text) menu[#menu + 1] = prefix .. k .. ":" .. tostring(text); return node(prefix .. "  ") end end })
end
rawset(MenuUtil, "CreateContextMenu", function(owner, build) build(owner, node("")) end)
button.__scripts.OnClick(button, "RightButton")
out("menu: " .. table.concat(menu, " | "))

-- the Forever start page rows
if SM.ForeverWindow and SM.ForeverWindow.LayoutStartPage then
    SM.UpdateStoryDetail(nil); flush()
    SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
    local rows = {}
    for _, o in ipairs(ALL_OBJECTS) do
        if o.__text == "Volume" or o.__text == "Stop on leaving" or o.__text == "Voices" or o.__text == "100%" then
            local p = o.__parent
            while p and p.__parent and p.__parent ~= SM.DetailUI.detailChild and not rawget(p, "def") do p = p.__parent end
            rows[#rows + 1] = o.__text .. "=" .. ((p and p.__shown) and "shown" or "hidden")
        end
    end
    out("start page: " .. table.concat(rows, ", "))
end
os.exit(0)
