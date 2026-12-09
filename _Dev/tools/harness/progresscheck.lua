-- The harness's progresscheck test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

-- Checks every story this character has, as _Dev/tools/
-- story-progress-check.mjs runs it for each race and class. Each problem
-- is a line "PROBLEM <kind> | <story> | <detail>":
--   empty-chapter       a chapter shown with no quest for the character
--                       (it drew as 0 / 0 quests)
--   finished-untouched  a story finished with no quest done
--   lookup              a quest the character can do that a turn-in
--                       doesn't find (no banner, no story in chat)
--   legacy              a Legacy challenge only on chapters the character
--                       doesn't see (WoW Forever, the only client that
--                       shows them)
--   side-quests         a chapter with main quests that its optional
--                       quests alone complete
local function problem(kind, story, detail)
    io.stdout:write(("PROBLEM %s | %s | %s\n"):format(kind, story, detail))
end
local done = {}
rawset(C_QuestLog, "IsQuestFlaggedCompleted", function(id) return done[id] or false end)
rawset(C_QuestLog, "GetLogIndexForQuestID", function() return nil end)
GetQuestLogIndexByID = function() return 0 end
local function useDone(set)
    done = set
    SM.InvalidateProgressCache()
end
local function forPlayer(q) return SM.IsQuestForPlayer(q) and not SM.ShouldHideQuest(q) end
local function challengesOf(ch)
    return ch.legacyChallenges or (ch.legacyChallenge and { ch.legacyChallenge }) or {}
end
local stories = SM.GetAllQuestlines()

useDone({})
for _, data in ipairs(stories) do
    local chapters = SM.GetAllChapters(data)
    local shown, onShown, hasMainQuest = {}, {}, false
    for _, ch in ipairs(chapters) do
        shown[ch] = true
        for _, pair in ipairs(challengesOf(ch)) do onShown[pair[1]] = true end
        local quests = ch.quests or {}
        local any = false
        for _, q in ipairs(quests) do
            if SM.IsQuestForPlayer(q) then any = true end
            if forPlayer(q) then
                if not q.optional and q.id then hasMainQuest = true end
                for _, id in ipairs(SM.GetQuestIDs(q)) do
                    local story = SM.FindQuestStory(id)
                    if not story then
                        problem("lookup", data.title, ("%s (%d) in %s isn't found on turn-in"):format(q.name or "?", id, ch.chapter))
                    end
                end
            end
        end
        if #quests > 0 and not any then problem("empty-chapter", data.title, ch.chapter) end
    end
    if hasMainQuest and SM.IsStoryFinished(data) then
        problem("finished-untouched", data.title, "finished with no quest done")
    end
    for _, section in ipairs(SM.ForeverWindow and { data.prereqs or {}, data.chapters or {}, data.insurrection or {} } or {}) do
        for _, ch in ipairs(section) do
            if not shown[ch] and SM.IsContentAvailableForClient(ch)
                and not (ch.faction and ch.faction ~= UnitFactionGroup("player")) then
                for _, pair in ipairs(challengesOf(ch)) do
                    if not onShown[pair[1]] then
                        problem("legacy", data.title, ("challenge %d is only on %s, which this character doesn't see"):format(pair[1], ch.chapter))
                    end
                end
            end
        end
    end
end

-- Every optional quest done and no main one. A quest that is a main quest
-- anywhere stays undone, so a shared ID can't stand in for it.
local optional, main = {}, {}
for _, data in ipairs(stories) do
    for _, ch in ipairs(SM.GetAllChapters(data)) do
        for _, q in ipairs(ch.quests or {}) do
            for _, id in ipairs(SM.GetQuestIDs(q)) do
                if q.optional then optional[id] = true else main[id] = true end
            end
        end
    end
end
for id in pairs(main) do optional[id] = nil end
useDone(optional)
for _, data in ipairs(stories) do
    for _, ch in ipairs(SM.GetAllChapters(data)) do
        local mainQuests = 0
        for _, q in ipairs(ch.quests or {}) do
            if forPlayer(q) and not q.optional then mainQuests = mainQuests + 1 end
        end
        local d, n = SM.GetChapterProgress(ch)
        if mainQuests > 0 and n > 0 and d >= n then problem("side-quests", data.title, ch.chapter) end
    end
end
os.exit(0)
