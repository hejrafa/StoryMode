-- The harness's journal test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

local done = os.getenv("COMPLETED")
rawset(C_QuestLog, "IsQuestFlaggedCompleted", function(id)
    if not done then return true end
    for d in done:gmatch("%d+") do if tonumber(d) == id then return true end end
    return false
end)
local played, spoken = {}, 0
PlaySoundFile = function(file, channel) played[#played + 1] = file .. " (" .. tostring(channel) .. ")"; return true, #played end
StopSound = function() end
rawset(C_VoiceChat, "SpeakText", function() spoken = spoken + 1 end)
local data
for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
assert(data, "no Shady Rest Inn for this character")
local layoutJournal = SM.LayoutJournalTab
SM.LayoutJournalTab = function(...) return layoutJournal(...) end
if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
io.stderr:write("current story: " .. tostring(SM.GetCurrentStoryData() and SM.GetCurrentStoryData().title) .. "\n")
local entries = SM.DetailUI.sJournalEntries
if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
local dbg = {}
for i, ch in ipairs(SM.GetAllChapters(data)) do local d, n = SM.GetChapterProgress(ch); dbg[#dbg + 1] = ch.chapter .. "=" .. d .. "/" .. n end
io.stderr:write("entries " .. #entries .. ", read aloud " .. tostring(SM.CanReadJournalAloud()) .. ", " .. table.concat(dbg, " ") .. "\n")
local button = entries[1] and entries[1].voice
assert(button and button.__scripts.OnClick, "no speaker button on the first journal entry")
if os.getenv("RECORDED_OFF") then SM.SetJournalRecordedVoices(false) end
-- the right-click menu, with a root that lists what it was given
local menu = {}
local root
root = setmetatable({}, { __index = function(_, k) return function(_, text) menu[#menu + 1] = k .. ":" .. tostring(text); return root end end })
rawset(MenuUtil, "CreateContextMenu", function(owner, build) build(owner, root) end)
button.__scripts.OnClick(button, "RightButton")
local tipStart = #trace
button.__scripts.OnEnter(button)
local tip = {}
for i = tipStart + 1, #trace do local s = trace[i]:match(':SetText%("(Voice: [^"]*)"') if s then tip[#tip + 1] = s end end
button.__scripts.OnClick(button, "LeftButton"); flush()
-- the Forever start page's settings: is the Recorded voices row shown?
local row = "no start page"
if SM.ForeverWindow and SM.ForeverWindow.LayoutStartPage then
    SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
    row = "no row"
    for _, o in ipairs(ALL_OBJECTS) do
        if o.__text == "Voices" then
            local p = o.__parent
            while p and p.__parent and p.__parent ~= SM.DetailUI.detailChild and not rawget(p, "def") do p = p.__parent end
            row = "row " .. ((p and p.__shown) and "shown" or "hidden")
        end
    end
end
tip[#tip + 1] = "| start page: " .. row
io.stdout:write(("%s %s %s%s: %d recordings played, %d lines by text-to-speech | switch shown %s | menu: %s | tooltip: %s\n"):format(client, tostring(raceFile), tostring(sexArg),
    os.getenv("RECORDED_OFF") and " (switch off)" or "", #played, spoken, tostring(SM.HasVoicePacks()), table.concat(menu, ", "):sub(1, 70), table.concat(tip, " ")))
for i = 1, math.min(3, #played) do io.stdout:write("   " .. played[i] .. "\n") end
os.exit(0)
