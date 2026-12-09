-- The harness's finishcheck test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

-- Replays a turn-in: DONE = quests already done, INLOG = quests in the
-- log, TURNIN = the quest handed in. LAG=1: the game hasn't flagged it
-- done (and still lists it) when the turn-in event's check runs.
local function ids(s) local t = {} for d in (s or ""):gmatch("%d+") do t[tonumber(d)] = true end return t end
local done, inLog = ids(os.getenv("DONE")), ids(os.getenv("INLOG"))
local turnIn = tonumber(os.getenv("TURNIN"))
rawset(C_QuestLog, "IsQuestFlaggedCompleted", function(id) return done[id] or false end)
rawset(C_QuestLog, "GetLogIndexForQuestID", function(id) return inLog[id] and 1 or nil end)
rawset(C_QuestLog, "GetInfo", function() return { isHidden = false, isTask = false } end)
done[turnIn] = nil; inLog[turnIn] = true
SM.InvalidateProgressCache(); SM.PrimeCompletionCaches()
SM.ShowStoryBanner = function(h, t) io.stdout:write("BANNER: " .. tostring(h) .. " / " .. tostring(t) .. "\n") end
SM.ShowStoryComplete = function(t) io.stdout:write("STORY COMPLETE: " .. tostring(t) .. "\n") end
local function handIn() done[turnIn] = true; inLog[turnIn] = nil end
if os.getenv("LAG") ~= "1" then handIn() end
local story, quest = SM.FindQuestStory(turnIn)
io.stdout:write("lookup: " .. tostring(story and story.title) .. " / " .. tostring(quest and quest.npc) .. "\n")
if SM.NoteQuestTurnedIn then SM.NoteQuestTurnedIn(turnIn) end
SM.CheckQuestCompletion(turnIn)
flushOnce()
if os.getenv("LAG") == "1" then handIn() end
flush()
if os.getenv("AFTER") then
    for _, e in ipairs({ "QUEST_LOG_UPDATE", "QUEST_REMOVED", "BAG_UPDATE_DELAYED" }) do
        if SM.FireTestEvent then SM.FireTestEvent(e) end
    end
    flush()
end
for _, d in ipairs(SM.GetAllQuestlines()) do
    if d.title == os.getenv("STORY") then
        SM.InvalidateProgressCache()
        local a, b, c, e = SM.GetCampaignProgress(d)
        io.stdout:write("finished now: " .. tostring(SM.IsStoryFinished(d)) .. "  progress: " .. tostring(a) .. "/" .. tostring(b) .. " chapters, " .. tostring(c) .. "/" .. tostring(e) .. " quests\n")
        for _, ch in ipairs(SM.GetAllChapters(d)) do local x, y = SM.GetChapterQuestCount(ch); io.stdout:write("  chapter " .. ch.chapter .. ": " .. x .. "/" .. y .. " quests\n") end
    end
end
os.exit(0)
