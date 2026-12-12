-- The harness's prereqcheck test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

-- Plays the character's stories with the addon's own lock and next-quest
-- code, against what the game wants done first (PREREQS, the file
-- story-prerequisite-check.mjs writes; empty for none). STORY: only that
-- one. Prints tab-separated lines: PROBLEM or LEAD, the kind, the quest,
-- the quest it needs (alternatives joined by |, 0 for none), the text.
local records = {}
local raceKey = raceFile == "Skyborne" and "Skyborne" .. faction or raceFile
local class = os.getenv("CLASS") or "MAGE"
local function names(list, name) return list == "" or ("," .. list .. ","):find("," .. name .. ",", 1, true) ~= nil end
if (os.getenv("PREREQS") or "") ~= "" then
    for line in io.lines(os.getenv("PREREQS")) do
        local id, needs, races, classes, name = line:match("^(%d+)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t(.*)$")
        local record = { name = name, needs = {}, forCharacter = names(races, raceKey) and names(classes, class) }
        for need in needs:gmatch("[^,]+") do
            local alternatives = {}
            for other in need:gmatch("%d+") do alternatives[#alternatives + 1] = tonumber(other) end
            record.needs[#record.needs + 1] = alternatives
        end
        records[tonumber(id)] = record
    end
end
local done, found = {}, {}
SM.IsQuestFlaggedCompleted = function(id) return done[id] or false end
rawset(C_QuestLog, "IsQuestFlaggedCompleted", SM.IsQuestFlaggedCompleted)
rawset(C_QuestLog, "GetLogIndexForQuestID", function() return nil end)
GetQuestLogIndexByID = function() return 0 end
-- Every profession and every secret, so their quests are checked too.
SM.PlayerHasProfession = function() return true end
SM.IsRevealed = function() return true end
SM.IsItemStepFound = function(item) return found[item] or false end
SM.InvalidateProgressCache()

local function title(id) return ("%d %s"):format(id, records[id] and records[id].name or "?") end
local function titles(list)
    local out = {}
    for _, id in ipairs(list) do out[#out + 1] = title(id) end
    return table.concat(out, " or ")
end
local checked = 0

local function checkStory(data)
    -- The story's quests for the character, and each by every ID it goes by.
    local entries, byID, gates = {}, {}, {}
    for _, ch in ipairs(SM.GetAllChapters(data)) do
        for _, gate in ipairs(ch.prerequisites or {}) do if gate.id then gates[gate.id] = true end end
        for i, q in ipairs(ch.quests or {}) do
            if SM.IsQuestForPlayer(q) then
                local e = { q = q, ch = ch, index = i, ids = {} }
                for _, id in ipairs(SM.GetQuestIDs(q)) do e.ids[#e.ids + 1] = id end
                if q.classicId then e.ids[#e.ids + 1] = q.classicId end
                for _, id in ipairs(e.ids) do
                    byID[id] = byID[id] or {}
                    table.insert(byID[id], e)
                end
                entries[#entries + 1] = e
            end
        end
    end
    local function report(type, kind, e, needs, text)
        io.stdout:write(table.concat({ type, kind, tostring(e.q.id or 0), table.concat(needs, "|"),
            ("%s | %s | %s %s%s: %s"):format(data.title, e.ch.chapter, tostring(e.q.id or "-"), e.q.name, e.q.optional and " (side quest)" or "", text) }, "\t") .. "\n")
    end
    -- A quest the player is told to do first (guidanceQuest) is in hand.
    local function isGuided(q, id)
        local hints = q.guidanceQuests or (q.guidanceQuest and { q.guidanceQuest }) or {}
        for _, hint in ipairs(hints) do if hint.id == id then return true end end
        return false
    end

    -- Each entry's needs that the story can see to: those with a quest of
    -- the story for each way the character could meet them.
    for _, e in ipairs(entries) do
        e.needs = {}
        local record
        for _, id in ipairs(e.ids) do record = record or records[id] end
        if next(records) and not record and #e.ids > 0 then report("LEAD", "unknown", e, { 0 }, "Questie doesn't have it") end
        for _, need in ipairs(record and record.needs or {}) do
            local mine, inStory, guided = {}, 0, false
            for _, id in ipairs(need) do
                if not records[id] or records[id].forCharacter then
                    mine[#mine + 1] = id
                    if byID[id] or gates[id] then inStory = inStory + 1 end
                    guided = guided or isGuided(e.q, id)
                end
            end
            if #mine > 0 and not guided then
                if inStory == #mine then
                    e.needs[#e.needs + 1] = mine
                elseif inStory > 0 then
                    report("LEAD", "either", e, mine, "needs " .. titles(mine) .. ", and the story has only some of them")
                else
                    report("LEAD", "missing", e, mine, "needs " .. titles(mine) .. ", which the story doesn't have")
                end
            end
        end
        checked = checked + 1
    end

    local function isMet(need)
        for _, id in ipairs(need) do if done[id] then return true end end
        return false
    end
    local function firstUnmet(e)
        for _, need in ipairs(e.needs) do if not isMet(need) then return need end end
    end
    local function finish(e)
        e.done = true
        for _, id in ipairs(e.ids) do done[id] = true end
        if e.q.item then found[e.q.item] = true end
    end
    local function startOver(avoid)
        done, found = {}, {}
        -- A chapter's prerequisites from outside the story are done.
        for id in pairs(gates) do done[id] = (not avoid[id] and not byID[id]) or nil end
        for _, e in ipairs(entries) do
            e.done, e.avoided = false, false
            for _, id in ipairs(e.ids) do if avoid[id] then e.avoided = true end end
        end
        SM.InvalidateProgressCache()
    end
    local function isOpen(e)
        return not SM.ShouldHideQuest(e.q) and cardLock(data, e.ch, e.index) == nil
    end

    -- early: a player who never does what a quest needs, but every other
    -- quest the cards offer and the game allows, mustn't see its card
    -- open. One playthrough serves every quest with the same need, and
    -- keeps off the branch that would hide the quest or what it needs
    -- (hideIf, path): Valley of Bones is one clan's path or the other's.
    local function addHiders(hiders, q)
        for _, id in ipairs(type(q.hideIf) == "table" and q.hideIf or { q.hideIf }) do hiders[#hiders + 1] = id end
        for _, e in ipairs(q.path and entries or {}) do
            if e.q.path and e.q.path ~= q.path then
                for _, id in ipairs(e.ids) do hiders[#hiders + 1] = id end
            end
        end
    end
    local playthroughs, order = {}, {}
    for _, e in ipairs(entries) do
        for _, need in ipairs(e.needs) do
            local hiders = {}
            addHiders(hiders, e.q)
            for _, id in ipairs(need) do
                for _, other in ipairs(byID[id] or {}) do addHiders(hiders, other.q) end
            end
            table.sort(hiders)
            local key = table.concat(need, "|") .. "/" .. table.concat(hiders, "|")
            if not playthroughs[key] then
                playthroughs[key] = { need = need, hiders = hiders }
                order[#order + 1] = playthroughs[key]
            end
            table.insert(playthroughs[key], e)
        end
    end
    local function playThrough(avoid)
        startOver(avoid)
        repeat
            local moved = false
            for _, e in ipairs(entries) do
                if not e.done and not e.avoided and not firstUnmet(e) and isOpen(e) then
                    finish(e)
                    moved = true
                end
            end
        until not moved
    end
    for _, play in ipairs(order) do
        local avoid = {}
        for _, id in ipairs(play.need) do avoid[id] = true end
        for _, id in ipairs(play.hiders) do avoid[id] = true end
        playThrough(avoid)
        for _, e in ipairs(play) do
            if isOpen(e) then report("PROBLEM", "early", e, play.need, "opens before " .. titles(play.need)) end
        end
    end

    -- never: with every quest done that can be, no card is left locked.
    playThrough({})
    for _, e in ipairs(entries) do
        if not SM.IsQuestEntryComplete(e.q) and not SM.ShouldHideQuest(e.q) then
            local lock = cardLock(data, e.ch, e.index)
            report("PROBLEM", "never", e, firstUnmet(e) or { 0 }, lock and "never opens: " .. plainText(lock) or "can't be done in the story's order")
        end
    end

    -- next, stuck: do what the story says is next, start to finish.
    startOver({})
    local last
    for _ = 1, #entries + 1 do
        SM.InvalidateProgressCache()
        local q, _, ch = SM.FindNextQuest(data)
        if not q then break end
        local e
        for _, other in ipairs(entries) do if other.q == q then e = other end end
        -- A chapter's prerequisite comes as a quest of its own, though it
        -- may be one of the story's (Rig Wars, which only has to be in
        -- the log for The Transpolyporter).
        if not e and q._isPrerequisiteForChapter then e = byID[q.id] and byID[q.id][1] end
        if not e or e == last then
            report("PROBLEM", "stuck", e or { q = q, ch = ch }, { 0 }, "stays the next quest once done")
            break
        end
        last = e
        local lock, need = cardLock(data, e.ch, e.index), firstUnmet(e)
        if lock then
            report("PROBLEM", "next", e, need or { 0 }, "is next, but its card says: " .. plainText(lock))
        elseif need then
            report("PROBLEM", "next", e, need, "is next before " .. titles(need))
        end
        finish(e)
    end
end

for _, data in ipairs(SM.GetAllQuestlines()) do
    if (os.getenv("STORY") or "") == "" or data.title == os.getenv("STORY") then
        if SM.IsContentAvailableForClient(data) and not (data.class and data.class ~= class)
            and not (data.faction and data.faction ~= faction) and not (data.race and data.race ~= raceFile) then
            checkStory(data)
        end
    end
end
io.stdout:write("CHECKED " .. checked .. "\n")
os.exit(0)
