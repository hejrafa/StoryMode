local addonName, SM = ...
local L = SM.L

local function GetPlayerFaction()
    return UnitFactionGroup("player")
end

local function GetPlayerRace()
    return select(2, UnitRace("player"))
end

local function GetPlayerClass()
    return select(2, UnitClass("player"))
end

local function PlayerMatches(value, playerValue)
    if type(value) == "table" then
        for _, candidate in ipairs(value) do
            if candidate == playerValue then return true end
        end
        return false
    end
    return value == playerValue
end

function SM.GetQuestIDs(q)
    if type(q) ~= "table" then return { q } end
    if q._questIDs then return q._questIDs end
    local ids = {}
    if q.id then ids[#ids + 1] = q.id end
    if q.altIds then
        for _, id in ipairs(q.altIds) do
            ids[#ids + 1] = id
        end
    end
    return ids
end

local function GetQuestLinkColor(color)
    color = color or "ffd200"
    if color:match("^ff%x%x%x%x%x%x$") then
        color = color:sub(3)
    end
    return color
end

function SM.GetQuestChatLink(questOrID, questName, color)
    color = GetQuestLinkColor(color)
    -- Guidance quests carry no id, so GetQuestIDs returns an empty list. Keep
    -- questID nil in that case (the plain-text fallback below handles it)
    -- rather than letting `and/or` fall through to the quest table itself.
    local questID
    if type(questOrID) == "table" then
        questID = SM.GetQuestIDs(questOrID)[1]
    else
        questID = questOrID
    end
    if not questID then
        return questName and ("|cff" .. color .. questName .. "|r") or nil
    end

    if not questName and type(questOrID) == "table" then
        questName = questOrID.name or questOrID.displayName
    end
    questName = questName or (QuestUtils_GetQuestName and QuestUtils_GetQuestName(questID))
    if not questName or questName == "" then
        questName = string.format(SM.L["Quest ID Format"], tostring(questID))
    end

    local senderGUID = UnitGUID and UnitGUID("player") or "0"
    return "|Hstorymodequest:" .. questID .. ":" .. senderGUID .. "|h|cff" .. color .. "[" .. questName .. "]|r|h"
end

local function NewWeakKeyCache()
    return setmetatable({}, { __mode = "k" })
end

local progressCache = {
    allChapters = NewWeakKeyCache(),
    chapterProgress = NewWeakKeyCache(),
    campaignProgress = NewWeakKeyCache(),
    nextQuest = NewWeakKeyCache(),
    takenPath = NewWeakKeyCache(),
}

function SM.InvalidateProgressCache()
    progressCache.allChapters = NewWeakKeyCache()
    progressCache.chapterProgress = NewWeakKeyCache()
    progressCache.campaignProgress = NewWeakKeyCache()
    progressCache.nextQuest = NewWeakKeyCache()
    progressCache.takenPath = NewWeakKeyCache()
    progressCache.overall = nil
    if SM.InvalidateStoryStateCache then SM.InvalidateStoryStateCache() end
end

-- Quests handed in this session. Right after QUEST_TURNED_IN the game can
-- still report a quest as not done and still in the log, and the turn-in's
-- chapter and story checks (the CHAPTER COMPLETE and STORY COMPLETE banners)
-- run before it catches up, so a quest counts as done once handed in. Taking
-- it again (a repeatable) clears it.
local turnedInThisSession = {}

function SM.NoteQuestTurnedIn(questID)
    if questID then turnedInThisSession[questID] = true end
end

function SM.NoteQuestAccepted(questID)
    if questID then turnedInThisSession[questID] = nil end
end

function SM.IsQuestComplete(questID)
    if turnedInThisSession[questID] then return true end
    return SM.IsQuestFlaggedCompleted(questID)
end

-- An item step (q.item, no quest behind it, as in a secret's hidden steps)
-- is done once the character has held the item, and stays done.
function SM.IsItemStepFound(itemID)
    if not itemID then return false end
    if SM.HasRecordedFoundItem and SM.HasRecordedFoundItem(itemID) then return true end
    if SM.PlayerHasItem and SM.PlayerHasItem(itemID) then
        if SM.RecordFoundItem then SM.RecordFoundItem(itemID) end
        return true
    end
    return false
end

-- A secret stays out of sight until the player has found a way in: one of
-- its revealedBy quests is in the log or done, or the character holds (or
-- has held) one of its revealedByItems. A secret story (Registry.lua) and a
-- secret chapter in a story everyone sees both use it. A secret chapter goes
-- after the story's other chapters, so they keep their places when it shows.
function SM.IsRevealed(t)
    if not (t.revealedBy or t.revealedByItems) then return true end
    for _, questID in ipairs(t.revealedBy or {}) do
        if SM.IsQuestComplete(questID) or SM.IsQuestInLog(questID) then return true end
    end
    for _, itemID in ipairs(t.revealedByItems or {}) do
        if SM.IsItemStepFound(itemID) then return true end
    end
    return false
end

function SM.IsQuestEntryComplete(q)
    if q.item and SM.IsItemStepFound(q.item) then return true end
    for _, questID in ipairs(SM.GetQuestIDs(q)) do
        if SM.IsQuestComplete(questID) then return true end
    end
    -- A breadcrumb (breadcrumbFor = the quest it leads to) can't be taken once
    -- that quest is accepted or done, so it counts as done with it.
    if q.breadcrumbFor and (SM.IsQuestComplete(q.breadcrumbFor) or SM.IsQuestInLog(q.breadcrumbFor)) then return true end
    -- The game never flags a quest you can repeat (repeatable) as done, so
    -- Story Mode goes by its own record of the turn-in, or by the quest that
    -- can't be done without it (neededFor): Donova only takes the Videre
    -- Elixir Gregan's quest rewards. Taking it again puts it back in the log.
    if q.repeatable and not SM.IsQuestEntryInLog(q)
        and (SM.GetQuestTurnInDate(q) or (q.neededFor and SM.IsQuestComplete(q.neededFor))) then
        return true
    end
    return false
end

function SM.IsQuestForPlayer(q)
    if not SM.IsContentAvailableForClient(q) then return false end
    if q.faction and q.faction ~= GetPlayerFaction() then return false end
    if q.class then
        local playerClass = GetPlayerClass()
        if not PlayerMatches(q.class, playerClass) then return false end
    end
    if q.race then
        local playerRace = GetPlayerRace()
        if not PlayerMatches(q.race, playerRace) then return false end
    end
    if q.excludeRace then
        local playerRace = GetPlayerRace()
        if PlayerMatches(q.excludeRace, playerRace) then return false end
    end
    return true
end

-- Whether the player knows a spell the quest's branch teaches (branchSpells:
-- a profession specialization, such as Tribal Leatherworking).
local function KnowsBranchSpell(q)
    if not (q.branchSpells and IsPlayerSpell) then return false end
    for _, spellID in ipairs(q.branchSpells) do
        if IsPlayerSpell(spellID) then return true end
    end
    return false
end

-- A quest for a profession (profession: its skill line) isn't for players
-- without it, as the game never offers it to them: The Spectral Chalice
-- wants a miner, Lorax a blacksmith. Not once it's in the log or done,
-- though. A chapter or story of nothing but such quests (The Whispering
-- Wood's crafters) hides from them too.
function SM.LacksQuestProfession(q)
    if q.profession and not SM.PlayerHasProfession(q.profession)
        and not SM.IsQuestEntryInLog(q) and not SM.IsQuestEntryComplete(q) then
        return true
    end
    return false
end

-- A story can split into paths the player picks between (path on each of
-- their quests): in The Valley of Bones, riding with the Magram or with the
-- Gelkis. The one taken is the one with the most quests done, so a player who
-- changes sides is followed there. Nil while none is ahead: the player hasn't
-- chosen yet, or has done as much for each.
function SM.GetTakenPath(data)
    if not data then return nil end
    local cached = progressCache.takenPath[data]
    if cached ~= nil then return cached or nil end

    local done = {}
    for _, ch in ipairs(data.chapters or {}) do
        for _, q in ipairs(ch.quests or {}) do
            if q.path and SM.IsQuestForPlayer(q) and SM.IsQuestEntryComplete(q) then
                done[q.path] = (done[q.path] or 0) + 1
            end
        end
    end
    local taken, most = false, 0
    for path, count in pairs(done) do
        if count > most then
            taken, most = path, count
        elseif count == most then
            taken = false
        end
    end
    progressCache.takenPath[data] = taken
    return taken or nil
end

-- A branch the player didn't take (showIf / hideIf / path) hides, but never a
-- quest in the log: the player is on it, whichever branch it belongs to
-- (Valley of Bones players can start both clans' paths). Nor does the
-- branch whose spell the player knows: that is the one they took, whatever
-- the other branches' quests report. WoW Forever reports every quest of an
-- exclusive choice done once the player has done one of them, which would
-- hide the taken branch along with the rest.
function SM.ShouldHideQuest(q)
    if SM.LacksQuestProfession(q) then return true end
    if (q.showIf or q.hideIf or q.path) and SM.IsQuestEntryInLog(q) then return false end
    if KnowsBranchSpell(q) then return false end
    if q.path then
        local taken = SM.GetTakenPath(q._story)
        if taken and taken ~= q.path then return true end
    end
    if q.showIf then
        if not SM.IsQuestComplete(q.showIf) then return true end
    elseif q.hideIf then
        local ids = type(q.hideIf) == "table" and q.hideIf or { q.hideIf }
        for _, hid in ipairs(ids) do
            if SM.IsQuestComplete(hid) then return true end
        end
    end
    return false
end

-- Whether a chapter quest's afterQuest leads back to q, directly or through
-- other quests of the chapter.
local function ComesAfter(laterQuest, q, chapterQuests, depth)
    local after = laterQuest.afterQuest
    if not after or depth > #chapterQuests then return false end
    for _, afterID in ipairs(type(after) == "table" and after or { after }) do
        if afterID == q.id or afterID == q.classicId then return true end
        for _, other in ipairs(chapterQuests) do
            if other ~= laterQuest and (other.id == afterID or other.classicId == afterID)
                and ComesAfter(other, q, chapterQuests, depth + 1) then
                return true
            end
        end
    end
    return false
end

-- Two quests on different paths (path, above) say nothing about each other:
-- neither comes before or after the other.
local function OnAnotherPath(q, other)
    return q ~= nil and other ~= nil and q.path ~= nil and other.path ~= nil and q.path ~= other.path
end

function SM.IsQuestEffectivelyComplete(questIndex, chapterQuests)
    local q = chapterQuests[questIndex]
    -- Quests for the opposing faction, or hidden by a choice the player made
    -- (hideIf / showIf), are irrelevant.
    if not SM.IsQuestForPlayer(q) or SM.ShouldHideQuest(q) then return true end

    if SM.IsQuestEntryInLog(q) then return false end
    if SM.IsQuestEntryComplete(q) then return true end

    for i = 1, questIndex - 1 do
        if SM.IsQuestForPlayer(chapterQuests[i]) and not OnAnotherPath(q, chapterQuests[i])
            and SM.IsQuestEntryInLog(chapterQuests[i]) then
            return false
        end
    end

    -- A later quest done means this one was passed. An optional side quest
    -- listed after the main chain says nothing about it, though: turning in
    -- the Vivian Lagrave breadcrumb marked all of The Warchief's Rescue done.
    -- Nor does one side quest say anything about another, unless it comes
    -- after it in a chain: turning in Yuka Screwspigot opened the second
    -- Dark Iron Legacy before the first was done.
    for i = questIndex + 1, #chapterQuests do
        local laterQuest = chapterQuests[i]
        if laterQuest and not laterQuest.parallel and not OnAnotherPath(q, laterQuest)
            and not (laterQuest.optional and not (q.optional and ComesAfter(laterQuest, q, chapterQuests, 1)))
            and SM.IsQuestForPlayer(laterQuest) and not SM.ShouldHideQuest(laterQuest)
            and SM.IsQuestEntryComplete(laterQuest) then
            return true
        end
    end

    return false
end

-- Whether an afterQuest no longer holds up the quest that names it. A main
-- quest counts as passed once a later one is done. A side quest doesn't: it
-- has to be done itself, or a quest that comes after it. Finishing the
-- Fordrings' chapter opened All Along the Watchtowers to players who had
-- never done Clear the Way, which the game wants first.
local function IsAfterQuestMet(questIndex, chapterQuests)
    local q = chapterQuests[questIndex]
    if not q.optional then return SM.IsQuestEffectivelyComplete(questIndex, chapterQuests) end
    if SM.IsQuestEntryInLog(q) then return false end
    if SM.IsQuestEntryComplete(q) then return true end
    for _, other in ipairs(chapterQuests) do
        if other ~= q and SM.IsQuestForPlayer(other) and SM.IsQuestEntryComplete(other)
            and ComesAfter(other, q, chapterQuests, 1) then
            return true
        end
    end
    return false
end

-- Explorer mode reveals a quest once it's done, in the log or passed, or
-- it's the one the story sends the player to next (nextQuestID, from
-- SM.FindNextQuest); its card shows nothing of the others. Passing an
-- optional quest doesn't reveal it: the player never saw it. The same rule
-- as the cards' (QuestCard.lua SetLegacyState).
function SM.IsQuestDiscovered(questIndex, chapterQuests, nextQuestID)
    local q = chapterQuests[questIndex]
    if SM.IsQuestEntryInLog(q) or SM.IsQuestEntryComplete(q) then return true end
    if not q.optional and SM.IsQuestEffectivelyComplete(questIndex, chapterQuests) then return true end
    if nextQuestID then
        for _, questID in ipairs(SM.GetQuestIDs(q)) do
            if questID == nextQuestID then return true end
        end
    end
    return false
end

-- ── Dungeon and raid quests ─────────────────────────────────────────────
-- A quest's kind comes from the game's own quest tag (Dungeon, Raid), unless
-- the story data's instance field says otherwise: for the few quests the game
-- leaves untagged, or tags wrong (The Mad King on WoW Forever).
-- The game knows a tag once it has loaded the quest, and a quest's kind never
-- changes, so the answer is kept per account (StoryModeDB.questInstanceTypes).
local INSTANCE_TAG_TYPES = { [81] = "dungeon", [62] = "raid", [88] = "raid", [89] = "raid" }

local function IsQuestDataLoaded(questID)
    if C_QuestLog and C_QuestLog.IsQuestDataCached then
        local ok, cached = pcall(C_QuestLog.IsQuestDataCached, questID)
        if ok and cached ~= nil then return cached and true or false end
    end
    local title = C_QuestLog and C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(questID)
    return title ~= nil and title ~= ""
end

-- "dungeon", "raid" or "none" for one quest ID; nil while the game hasn't
-- loaded the quest.
local function QuestIDInstanceType(questID)
    local known = StoryModeDB and StoryModeDB.questInstanceTypes
    if known and known[questID] then return known[questID] end
    if not (C_QuestLog and C_QuestLog.GetQuestTagInfo) then return "none" end
    local info = C_QuestLog.GetQuestTagInfo(questID)
    local kind = info and INSTANCE_TAG_TYPES[info.tagID]
    if not kind then
        if not IsQuestDataLoaded(questID) then return nil end
        kind = "none"
    end
    if StoryModeDB then
        StoryModeDB.questInstanceTypes = StoryModeDB.questInstanceTypes or {}
        StoryModeDB.questInstanceTypes[questID] = kind
    end
    return kind
end

-- "dungeon", "raid" or "none" for a story quest. nil while the game still has
-- to load some of its IDs, which come second (a list) so they can be loaded.
function SM.GetQuestInstanceType(q)
    if q.instance then return q.instance end
    local unknown
    for _, questID in ipairs(SM.GetQuestIDs(q)) do
        local kind = QuestIDInstanceType(questID)
        if kind == "dungeon" or kind == "raid" then return kind end
        if kind == nil then
            unknown = unknown or {}
            unknown[#unknown + 1] = questID
        end
    end
    if unknown then return nil, unknown end
    return "none"
end

function SM.IsQuestInLog(questID)
    -- A quest just handed in can linger in the log for a moment (see above).
    if turnedInThisSession[questID] then return false end
    return SM.GetLogIndexForQuestID(questID) ~= nil
end

function SM.IsQuestEntryInLog(q)
    for _, questID in ipairs(SM.GetQuestIDs(q)) do
        if SM.IsQuestInLog(questID) then return true, questID end
    end
    return false, nil
end

function SM.IsStoryActive(data)
    if not data then return false end
    for _, ch in ipairs(SM.GetAllChapters(data)) do
        if ch.quests then
            for _, q in ipairs(ch.quests) do
                if SM.IsQuestForPlayer(q) and not SM.ShouldHideQuest(q) and SM.IsQuestEntryInLog(q) then
                    return true
                end
            end
        end
    end
    return false
end

-- The chapters this character sees. includeSecret adds the secret chapters
-- not found yet (Registry.lua prepares them with the rest); that list isn't
-- cached.
function SM.GetAllChapters(data, includeSecret)
    if not includeSecret and progressCache.allChapters[data] then return progressCache.allChapters[data] end
    local all = {}
    local playerFaction = GetPlayerFaction()

    -- A chapter whose quests all belong to other races, classes or factions
    -- (another starting race's first errand, say) has nothing for this
    -- character. Chapters without quests (lore, replays) still show.
    local function HasQuestForPlayer(ch)
        if not ch.quests or #ch.quests == 0 then return true end
        for _, q in ipairs(ch.quests) do
            if SM.IsQuestForPlayer(q) and not SM.LacksQuestProfession(q) then return true end
        end
        return false
    end

    local function ShouldShowChapter(ch)
        if not SM.IsContentAvailableForClient(ch) then return false end
        if ch.faction and ch.faction ~= playerFaction then return false end
        if not includeSecret and not SM.IsRevealed(ch) then return false end
        return HasQuestForPlayer(ch)
    end

    if data.prereqs then
        for _, ch in ipairs(data.prereqs) do
            if ShouldShowChapter(ch) then
                ch._section = 1
                all[#all + 1] = ch
            end
        end
    end
    if data.chapters then
        for _, ch in ipairs(data.chapters) do
            if ShouldShowChapter(ch) then
                ch._section = 2
                all[#all + 1] = ch
            end
        end
    end
    if data.insurrection then
        for _, ch in ipairs(data.insurrection) do
            if ShouldShowChapter(ch) then
                ch._section = 3
                all[#all + 1] = ch
            end
        end
    end
    if #all == 0 and data.startQuest then
        all[#all + 1] = {
            chapter = data.title,
            summary = data.description,
            recap = data.description,
            quests = { data.startQuest },
            _section = 2,
        }
    end
    if not includeSecret then progressCache.allChapters[data] = all end
    return all
end

function SM.GetStoryAchievements(data)
    local ids, seen = {}, {}
    local function add(id)
        if type(id) == "string" then
            local target = id:lower()
            for scan = 1, 50000 do
                local _, scanName = GetAchievementInfo(scan)
                if scanName and scanName:lower() == target then id = scan; break end
            end
            if type(id) ~= "number" then return end
        end
        if id and not seen[id] then
            seen[id] = true
            local _, name = GetAchievementInfo(id)
            if name then ids[#ids + 1] = id end
        end
    end

    if data.achievements then
        for _, id in ipairs(data.achievements) do add(id) end
    else
        add(data.achievementID)
    end
    for _, ch in ipairs(SM.GetAllChapters(data)) do
        add(ch.achievementID)
    end
    return ids
end

function SM.GetStoryFactions(data)
    if not data then return nil end
    if SM.IsClassicClient() then return nil end
    local faction = GetPlayerFaction()
    return (data.factionsByFaction and data.factionsByFaction[faction]) or data.factions
end

function SM.GetChapterProgress(ch)
    local cached = progressCache.chapterProgress[ch]
    if cached then return cached.done, cached.total end
    local currentStoryData = ch and ch._story or (SM.GetCurrentStoryData and SM.GetCurrentStoryData())

    if ch.loreOnly then
        if currentStoryData and SM.IsLoreChapterViewed(currentStoryData.title, ch.chapter) then
            progressCache.chapterProgress[ch] = { done = 1, total = 1 }
            return 1, 1
        end
        progressCache.chapterProgress[ch] = { done = 0, total = 0 }
        return 0, 0
    end
    if ch.replayable and currentStoryData and SM.IsChapterPlayed(currentStoryData.title, ch.chapter) then
        progressCache.chapterProgress[ch] = { done = 1, total = 1 }
        return 1, 1
    end

    local total, done = 0, 0
    local optionalTotal, optionalDone = 0, 0
    for i, q in ipairs(ch.quests or {}) do
        if SM.IsQuestForPlayer(q) and not SM.ShouldHideQuest(q) then
            if q.optional then
                optionalTotal = optionalTotal + 1
                if SM.IsQuestEntryComplete(q) then optionalDone = optionalDone + 1 end
            else
                total = total + 1
                if SM.IsQuestEffectivelyComplete(i, ch.quests) then done = done + 1 end
            end
        end
    end

    if total == 0 and optionalTotal > 0 then
        progressCache.chapterProgress[ch] = { done = optionalDone, total = optionalTotal }
        return optionalDone, optionalTotal
    end

    if total > 0 then
        progressCache.chapterProgress[ch] = { done = done, total = total }
        return done, total
    end

    if ch.achievementID then
        local _, _, _, completed = GetAchievementInfo(ch.achievementID)
        if completed then
            progressCache.chapterProgress[ch] = { done = 1, total = 1 }
            return 1, 1
        end
    end
    if ch.completionAchievementID then
        local _, _, _, completed = GetAchievementInfo(ch.completionAchievementID)
        if completed then
            progressCache.chapterProgress[ch] = { done = 1, total = 1 }
            return 1, 1
        end
    end

    progressCache.chapterProgress[ch] = { done = 0, total = 0 }
    return 0, 0
end

-- A chapter's quests done and in all for display, optional ones included, as
-- the story's count has them. Whether the chapter is finished stays
-- GetChapterProgress's call, from its required quests alone.
function SM.GetChapterQuestCount(ch)
    local done, total = SM.GetChapterProgress(ch)
    if ch.loreOnly or ch.replayable then return done, total end
    local required, optionalTotal, optionalDone = 0, 0, 0
    for _, q in ipairs(ch.quests or {}) do
        if SM.IsQuestForPlayer(q) and not SM.ShouldHideQuest(q) then
            if q.optional then
                optionalTotal = optionalTotal + 1
                if SM.IsQuestEntryComplete(q) then optionalDone = optionalDone + 1 end
            else
                required = required + 1
            end
        end
    end
    -- With no required quests, GetChapterProgress already counts the optional ones.
    if required == 0 then return done, total end
    return done + optionalDone, total + optionalTotal
end

-- The story's quests done and in all, optional ones included, so the count
-- still shows what's left after the story is finished. Whether it is
-- finished is FindNextQuest's call, which skips optional quests.
function SM.GetCampaignProgress(data)
    local cached = progressCache.campaignProgress[data]
    if cached then return cached.done, cached.total end
    local total, done = 0, 0
    for _, ch in ipairs(SM.GetAllChapters(data)) do
        for _, q in ipairs(ch.quests or {}) do
            if SM.IsQuestForPlayer(q) and not SM.ShouldHideQuest(q) then
                total = total + 1
                if SM.IsQuestEntryComplete(q) then done = done + 1 end
            end
        end
    end

    progressCache.campaignProgress[data] = { done = done, total = total }
    return done, total
end

-- Every story this character has, finished and in all, and their quests done
-- and in all, for the start page's bar. A quest two stories share counts
-- once. Stories count as the story list's Complete filter does.
function SM.GetOverallProgress()
    local cached = progressCache.overall
    if cached then return cached[1], cached[2], cached[3], cached[4] end
    local storiesDone, storiesTotal, questsDone, questsTotal = 0, 0, 0, 0
    local seen = {}
    for _, data in ipairs(SM.GetAllQuestlines and SM.GetAllQuestlines() or {}) do
        storiesTotal = storiesTotal + 1
        local state = SM.GetStoryState(data)
        if state and state.isFinished then storiesDone = storiesDone + 1 end
        for _, ch in ipairs(SM.GetAllChapters(data)) do
            for _, q in ipairs(ch.quests or {}) do
                local key = q.id or q
                if not seen[key] and SM.IsQuestForPlayer(q) and not SM.ShouldHideQuest(q) then
                    seen[key] = true
                    questsTotal = questsTotal + 1
                    if SM.IsQuestEntryComplete(q) then questsDone = questsDone + 1 end
                end
            end
        end
    end
    -- Not before the stories are registered, or the bar would stay hidden.
    if storiesTotal > 0 then
        progressCache.overall = { storiesDone, storiesTotal, questsDone, questsTotal }
    end
    return storiesDone, storiesTotal, questsDone, questsTotal
end

function SM.GetFirstUnmetChapterPrerequisite(ch)
    if not ch or not ch.prerequisites then return nil end
    for _, req in ipairs(ch.prerequisites) do
        if req.id and not SM.IsQuestComplete(req.id) and not SM.IsQuestInLog(req.id) then
            return req
        end
    end
    return nil
end

function SM.GetQuestLockReason(data, ch, questIndex)
    if not data or not ch then return nil end

    local function Highlight(text)
        return "|cffffd200" .. text .. "|r"
    end

    local function QuestLink(quest)
        return SM.GetQuestChatLink(quest, quest and quest.name)
    end

    local playerLevel = UnitLevel("player") or 0
    if data.requiredLevel and playerLevel < data.requiredLevel then
        return string.format(L["Lock Required Level Format"], data.requiredLevel)
    end
    if ch.requiredLevel and playerLevel < ch.requiredLevel then
        return string.format(L["Lock Required Level Format"], ch.requiredLevel)
    end

    local unmetPrereq = SM.GetFirstUnmetChapterPrerequisite(ch)
    if unmetPrereq then
        local questName = QuestLink(unmetPrereq)
        if unmetPrereq.npc and unmetPrereq.npc ~= "" then
            return string.format(L["Lock Pick Up Quest Format"], questName, Highlight(unmetPrereq.npc))
        end
        return string.format(L["Lock Complete Quest Format"], questName)
    end

    local currentQuest = ch.quests and questIndex and ch.quests[questIndex] or nil
    -- A quest that needs particular quests first (afterQuest: an ID, or a list
    -- of them) waits for each one that's for the player, optional or not: the
    -- game won't offer it before. A list covers a quest that needs each side's
    -- or class's version of a step, or several steps. The quest is looked for
    -- in the chapter, then in the story's other chapters: a chapter that
    -- carries on another's chain starts with a quest the game only offers
    -- once that chain's last step is done (The Eastern Kingdoms, after What
    -- Is Going On?), so its card says so instead of offering Track Quest.
    local after = currentQuest and currentQuest.afterQuest
    if after then
        local function Find(quests, afterID)
            for i, q in ipairs(quests or {}) do
                -- On Forever a quest may carry Forever's ID, with the data's in classicId.
                if q ~= currentQuest and (q.id == afterID or q.classicId == afterID)
                    and SM.IsQuestForPlayer(q) and not SM.ShouldHideQuest(q) then
                    return q, i
                end
            end
        end
        for _, afterID in ipairs(type(after) == "table" and after or { after }) do
            local q, i = Find(ch.quests, afterID)
            local quests = ch.quests
            if not q then
                for _, other in ipairs(SM.GetAllChapters(data)) do
                    if other ~= ch then
                        q, i = Find(other.quests, afterID)
                        if q then quests = other.quests; break end
                    end
                end
            end
            if q and not IsAfterQuestMet(i, quests) then
                return string.format(L["Lock Complete Previous Quest Format"], QuestLink(q))
            end
        end
    end
    -- A side quest waits only for the quests its afterQuest names, not for the
    -- main chain listed before it: Ramstein doesn't need Demetria dead.
    if questIndex and questIndex > 1 and not (currentQuest and (currentQuest.parallel or currentQuest.optional)) then
        local prevIndex = questIndex - 1
        local prevQuest = ch.quests and ch.quests[prevIndex]
        while prevQuest and (prevQuest.optional or OnAnotherPath(currentQuest, prevQuest)
            or not SM.IsQuestForPlayer(prevQuest) or SM.ShouldHideQuest(prevQuest)) do
            prevIndex = prevIndex - 1
            prevQuest = ch.quests and ch.quests[prevIndex]
        end
        if prevQuest and not SM.IsQuestEffectivelyComplete(prevIndex, ch.quests) then
            return string.format(L["Lock Complete Previous Quest Format"], QuestLink(prevQuest))
        end
    end

    return SM.GetUnmetReputationText(currentQuest)
end

-- A quest the game only offers at a reputation level says so in its data
-- (requiredRep = { faction = ID, standing = 1 to 8, Hated to Exalted }), and
-- its card says so while the player is below it, in the game's own words:
-- "Requires Timbermaw Hold - Neutral". Ekkal won't offer Report to Rageroar
-- before that, and nothing in the game tells the player why.
function SM.GetUnmetReputationText(quest)
    local req = quest and quest.requiredRep
    if not (req and req.faction and req.standing) then return nil end
    local info = SM.GetFactionDataByID and SM.GetFactionDataByID(req.faction)
    local reaction = info and info.reaction
    if not (info and info.name and reaction and reaction >= 1) or reaction >= req.standing then return nil end
    local key = "FACTION_STANDING_LABEL" .. req.standing
    local label = (UnitSex and UnitSex("player") == 3 and _G[key .. "_FEMALE"]) or _G[key] or tostring(req.standing)
    return string.format(ITEM_REQ_REPUTATION or "Requires %s - %s", info.name, label)
end

function SM.GetQuestlineGateReason(data, ch)
    if not data then return nil end

    local playerLevel = UnitLevel("player") or 0
    if data.requiredLevel and playerLevel < data.requiredLevel then
        return string.format(L["Lock Required Level Format"], data.requiredLevel)
    end
    if ch and ch.requiredLevel and playerLevel < ch.requiredLevel then
        return string.format(L["Lock Required Level Format"], ch.requiredLevel)
    end

    return nil
end

function SM.FindNextQuest(data)
    local cached = progressCache.nextQuest[data]
    if cached then
        return cached.quest, cached.chapter, cached.chapterData
    end
    local chapters = SM.GetAllChapters(data)
    local hasPrereqProgress = not data.prereqs

    if data.prereqs then
        for _, ch in ipairs(data.prereqs) do
            local d = SM.GetChapterProgress(ch)
            if d > 0 then hasPrereqProgress = true; break end
        end
    end

    local logCandidates = {}
    local readyCandidates = {}

    for chIdx, ch in ipairs(chapters) do
        -- Optional chapters remain visible in the track, but they do not keep
        -- the main story CTA from reaching "Story Finished".
        if not ch.optional then
            local unmetPrereq = SM.GetFirstUnmetChapterPrerequisite(ch)
            if unmetPrereq then
                readyCandidates[#readyCandidates + 1] = {
                    quest = {
                        id = unmetPrereq.id,
                        name = unmetPrereq.name,
                        npc = unmetPrereq.npc,
                        _isPrerequisiteForChapter = ch.chapter,
                    },
                    chapter = ch.chapter,
                    chapterData = ch,
                    section = ch._section or 1,
                    depth = 0,
                    order = chIdx,
                }
            else
                local chDone, chTotal = SM.GetChapterProgress(ch)
                if chDone < chTotal then
                    local section = ch._section or 1

                    for j, q in ipairs(ch.quests or {}) do
                        if not SM.IsQuestForPlayer(q) or SM.ShouldHideQuest(q) then
                            -- skip the opposing faction's variant, or a branch the player didn't take
                        elseif SM.IsQuestEntryInLog(q) then
                            logCandidates[#logCandidates + 1] = {
                                quest = q, chapter = ch.chapter,
                                chapterData = ch,
                                section = section, depth = j, order = chIdx,
                            }
                            break
                        elseif not SM.IsQuestEffectivelyComplete(j, ch.quests) then
                            if j == 1 then
                                if section >= 2 and hasPrereqProgress then
                                    readyCandidates[#readyCandidates + 1] = {
                                        quest = q, chapter = ch.chapter,
                                        chapterData = ch,
                                        section = section, depth = j, order = chIdx,
                                    }
                                elseif section == 1 and chDone == 0 and not hasPrereqProgress then
                                    readyCandidates[#readyCandidates + 1] = {
                                        quest = q, chapter = ch.chapter,
                                        chapterData = ch,
                                        section = section, depth = j, order = chIdx,
                                    }
                                end
                                break
                            elseif SM.IsQuestEffectivelyComplete(j - 1, ch.quests) then
                                readyCandidates[#readyCandidates + 1] = {
                                    quest = q, chapter = ch.chapter,
                                    chapterData = ch,
                                    section = section, depth = j, order = chIdx,
                                }
                                break
                            else
                                break
                            end
                        end
                    end
                end
            end
        end
    end

    table.sort(logCandidates, function(a, b)
        if a.section ~= b.section then return a.section < b.section end
        if a.order ~= b.order then return a.order < b.order end
        return a.depth < b.depth
    end)

    table.sort(readyCandidates, function(a, b)
        if a.section ~= b.section then return a.section < b.section end
        if a.order ~= b.order then return a.order < b.order end
        return a.depth < b.depth
    end)

    if #logCandidates > 0 then
        local best = logCandidates[1]
        progressCache.nextQuest[data] = { quest = best.quest, chapter = best.chapter, chapterData = best.chapterData }
        return best.quest, best.chapter, best.chapterData
    end
    if #readyCandidates > 0 then
        local best = readyCandidates[1]
        progressCache.nextQuest[data] = { quest = best.quest, chapter = best.chapter, chapterData = best.chapterData }
        return best.quest, best.chapter, best.chapterData
    end

    progressCache.nextQuest[data] = { quest = nil, chapter = nil, chapterData = nil }
    return nil, nil
end

-- The chapter the player is on, as an index into chapters (SM.GetAllChapters):
-- the one the story sends them to next, or else the first one still open (a
-- quest left, or a lore or replay chapter not yet seen), or the last once the
-- story is done. A story opens on it. A chapter whose quests all belong to the
-- path not taken (the other clan, say) counts nothing and is passed over.
function SM.GetCurrentChapterIndex(data, chapters)
    chapters = chapters or SM.GetAllChapters(data)
    local _, _, nextChapter = SM.FindNextQuest(data)
    if nextChapter then
        for i, ch in ipairs(chapters) do
            if ch == nextChapter then return i end
        end
    end
    for i, ch in ipairs(chapters) do
        local done, total = SM.GetChapterProgress(ch)
        if done < total or (total == 0 and (ch.loreOnly or ch.replayable)) then return i end
    end
    return math.max(#chapters, 1)
end

-- Whether the player has reached a chapter: it's done or under way (a quest
-- turned in or in the log), or it's where the story sends them next. Chapters
-- you watch or replay instead of quest through always count, since their
-- summary says what to do.
function SM.IsChapterReached(data, ch)
    if not (data and ch) then return false end
    if ch.loreOnly or ch.replayable then return true end
    if SM.GetChapterProgress(ch) > 0 then return true end
    for _, q in ipairs(ch.quests or {}) do
        if SM.IsQuestForPlayer(q) and SM.IsQuestEntryInLog(q) then return true end
    end
    local _, _, nextChapter = SM.FindNextQuest(data)
    if nextChapter then return nextChapter == ch end
    return SM.GetAllChapters(data)[1] == ch
end
