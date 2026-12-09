-- The harness's pageturn test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
PlaySoundFile = function() return true, 1 end
StopSound = function() end
local turns, sounds = 0, {}
PlaySound = function(id) sounds[#sounds + 1] = tostring(id) end
SOUNDKIT = setmetatable({ IG_ABILITY_PAGE_TURN = 12345 }, { __index = function() return 1 end })
-- paragraphs tall enough that the journal runs to several pages
methods.GetStringHeight = function() return 180 end
local data
for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
local entries = SM.DetailUI.sJournalEntries
local button
for _, e in ipairs(entries) do if e.voice and e.voice.__shown then button = e.voice break end end
io.stderr:write("journal layer: " .. tostring(SM.ForeverWindow.GetJournalLayer and SM.ForeverWindow.GetJournalLayer() and "yes" or "no")
    .. ", paging template known: " .. tostring(C_XMLUtil.GetTemplateInfo("PagingControlsHorizontalTemplate")) .. "\n")
sounds = {}
-- the page shown before and after each line of the reading
local pageTexts = {}
button.__scripts.OnClick(button, "LeftButton")
flush()
local pageTurns = 0
for _, id in ipairs(sounds) do if id == "12345" then pageTurns = pageTurns + 1 end end
local setPages = 0
for _, l in ipairs(trace) do if l:match("%.UpdateControls%(") then setPages = setPages + 1 end end
io.stdout:write(("page-turn sounds during the reading: %d (pager updates in the trace: %d)\n"):format(pageTurns, setPages))
os.exit(0)
