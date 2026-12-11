local _, SM = ...
local L = SM.L

-- ── The story list's search ──────────────────────────────────────────────
-- The Forever window's search box (StoryList.lua) finds a story by its title,
-- zone and chapters, and by the quests the player can see (all of them in
-- Guided mode, the revealed ones in Explorer mode): their title, giver, or
-- the dungeon or raid they're done in, by name or shorthand ("ubrs"; but
-- Attunement for Onyxia's attunement, as their cards say). A story found by a
-- quest opens on that quest's card.
local Search = {}
SM.StorySearch = Search

local searchWords
local searchTextCache = setmetatable({}, { __mode = "k" })
-- What the current search found in a story (see SearchStory), until the
-- search or the list changes.
local searchResults = setmetatable({}, { __mode = "k" })

-- The search ignores case, but string.lower only lowers A to Z: the accented
-- capitals of the European clients (Ä, É, Ñ, Œ) and the Cyrillic ones stay
-- as they are. FoldCase lowers those too, so "écarlate" finds "Écarlate"
-- and "воровская" finds "Воровская честь".
local CASE_FOLD = {}
do
    local function Utf8(codepoint)
        return string.char(0xC0 + math.floor(codepoint / 64), 0x80 + codepoint % 64)
    end
    local function Fold(upper, lower) CASE_FOLD[Utf8(upper)] = Utf8(lower) end
    for codepoint = 0xC0, 0xDE do
        if codepoint ~= 0xD7 then Fold(codepoint, codepoint + 0x20) end  -- À to Þ, but not ×
    end
    Fold(0x152, 0x153)  -- Œ
    Fold(0x178, 0xFF)   -- Ÿ
    for codepoint = 0x400, 0x40F do Fold(codepoint, codepoint + 0x50) end  -- Ѐ to Џ, Ё among them
    for codepoint = 0x410, 0x42F do Fold(codepoint, codepoint + 0x20) end  -- А to Я
end

local function FoldCase(text)
    return (text:lower():gsub("[\195\197\208][\128-\191]", CASE_FOLD))
end

-- The words a story is named by (its title and zone), and all it always
-- shows (those and its chapter names).
local storyNameCache = setmetatable({}, { __mode = "k" })
local function StoryNameTextOf(data)
    local text = storyNameCache[data]
    if text then return text end
    text = FoldCase((data.title or "") .. "\n" .. (data.zone or ""))
    storyNameCache[data] = text
    return text
end

local function StoryTextOf(data)
    local text = searchTextCache[data]
    if text then return text end
    local parts = { StoryNameTextOf(data) }
    for _, ch in ipairs(SM.GetAllChapters(data)) do
        parts[#parts + 1] = FoldCase(ch.chapter or "")
    end
    text = table.concat(parts, "\n")
    searchTextCache[data] = text
    return text
end

-- A quest's words: its title and who gives it.
local function QuestTextOf(q)
    local text = searchTextCache[q]
    if text then return text end
    text = FoldCase(table.concat({ q.displayName or "", q.name or "", q.npc or "" }, "\n"))
    searchTextCache[q] = text
    return text
end

-- The shorthand players type for the dungeon or raid a quest is done in
-- ("brd"), and for the part of it, in one whose parts are run on their own
-- ("brs ubrs"): Data/Forever/ForeverInstanceShorthands.lua.
local function InstanceShorthandOf(q)
    local area = SM.GetQuestInstanceArea and SM.GetQuestInstanceArea(q)
    local shorthand = area and SM.InstanceShorthands and SM.InstanceShorthands[area]
    if not shorthand then return nil end
    local wings = SM.InstanceWingShorthands
    if wings then
        for _, questID in ipairs(SM.GetQuestIDs(q)) do
            if wings[questID] then return shorthand .. " " .. wings[questID] end
        end
    end
    return shorthand
end

-- A quest's words with the dungeon or raid it's done in, as its card names it,
-- and its shorthand. An attunement quest (Onyxia's) says Attunement, as its
-- card does, and leaves its raid out: it isn't done there, and the search
-- should find the quest that is.
local placeTextCache = setmetatable({}, { __mode = "k" })
local function QuestPlaceTextOf(q)
    local text = placeTextCache[q]
    if text then return text end
    local instance
    if q.attunement then
        instance = L["Quest Status Attunement"]
    else
        instance = SM.GetQuestInstanceName and SM.GetQuestInstanceName(q)
        local shorthand = InstanceShorthandOf(q)
        if shorthand then instance = (instance and instance .. "\n" or "") .. shorthand end
    end
    text = instance and (QuestTextOf(q) .. "\n" .. FoldCase(instance)) or QuestTextOf(q)
    placeTextCache[q] = text
    return text
end

-- A quest's words with what its card asks of the player as well: the
-- objective ("Slay Overmaster Pyron"), when the client has the quest's text.
local objectiveTextCache = setmetatable({}, { __mode = "k" })
local function QuestObjectiveTextOf(q)
    local text = objectiveTextCache[q]
    if text then return text end
    local objective = SM.GetQuestCardObjectiveText and SM.GetQuestCardObjectiveText(q)
    text = objective and (QuestPlaceTextOf(q) .. "\n" .. FoldCase(objective)) or QuestPlaceTextOf(q)
    objectiveTextCache[q] = text
    return text
end

local function HasAllWords(text, words)
    for _, word in ipairs(words) do
        if not text:find(word, 1, true) then return false end
    end
    return true
end

-- How well a quest answers the search: 1, its title or giver holds every
-- word; 2, they do with the dungeon or raid it's done in ("deadmines" finds
-- Destruction in Deadmines before Red Silk Bandanas, a quest in there too),
-- its shorthand ("ubrs") or Attunement; 3 and 4, the same for the words the story's name, zone and
-- chapters lack (missing); 5 and 6, its objective holds them ("pyron" finds
-- Disharmony of Flame), unless hideObjective (Explorer mode's next quest,
-- whose card doesn't show it). nil when it doesn't answer it.
local function QuestMatchRank(q, words, missing, hideObjective)
    local text = QuestTextOf(q)
    if HasAllWords(text, words) then return 1 end
    local placeText = QuestPlaceTextOf(q)
    if placeText ~= text and HasAllWords(placeText, words) then return 2 end
    if #missing > 0 then
        if HasAllWords(text, missing) then return 3 end
        if placeText ~= text and HasAllWords(placeText, missing) then return 4 end
    end
    if hideObjective then return nil end
    local objectiveText = QuestObjectiveTextOf(q)
    if objectiveText == placeText then return nil end
    if HasAllWords(objectiveText, words) then return 5 end
    if #missing > 0 and HasAllWords(objectiveText, missing) then return 6 end
    return nil
end

-- Whether the search finds a story, and the quest it found there. The
-- story's own name or zone wins; then the first quest with the best rank
-- (QuestMatchRank; a chapter is often named after its quest). Only quests the
-- player can see count: every quest with a card in Guided mode, in Explorer
-- mode just the ones it has revealed.
local function SearchStory(data, words)
    if HasAllWords(StoryNameTextOf(data), words) then return true end
    local storyText = StoryTextOf(data)
    local missing = {}
    for _, word in ipairs(words) do
        if not storyText:find(word, 1, true) then missing[#missing + 1] = word end
    end
    local explorer = SM.IsExplorerMode and SM.IsExplorerMode()
    local nextQuestID
    if explorer then
        local nextQuest = SM.FindNextQuest(data)
        nextQuestID = nextQuest and nextQuest.id
    end
    local best, bestChapter, bestRank
    for chapterIndex, ch in ipairs(SM.GetAllChapters(data)) do
        if not ch.replayable then
            for questIndex, q in ipairs(ch.quests or {}) do
                local rank = QuestMatchRank(q, words, missing, explorer and nextQuestID ~= nil and q.id == nextQuestID)
                if rank and (not bestRank or rank < bestRank)
                    and SM.IsQuestForPlayer(q) and not SM.ShouldHideQuest(q)
                    and (not explorer or SM.IsQuestDiscovered(questIndex, ch.quests, nextQuestID)) then
                    if rank == 1 then return true, q, chapterIndex end
                    best, bestChapter, bestRank = q, chapterIndex, rank
                end
            end
        end
    end
    if best then return true, best, bestChapter end
    return #missing == 0
end

-- Searches for text, as typed in the box. Returns whether that changed the
-- words searched for (not just their case or the spaces between them).
function Search.SetText(text)
    local words = {}
    for word in FoldCase(strtrim(text or "")):gmatch("%S+") do words[#words + 1] = word end
    local key = table.concat(words, " ")
    if key == (searchWords and table.concat(searchWords, " ") or "") then return false end
    searchWords = #words > 0 and words or nil
    return true
end

function Search.IsActive()
    return searchWords ~= nil
end

-- Whether the search finds a story: every story when no search is on.
function Search.Matches(data)
    if not searchWords then return true end
    local result = searchResults[data]
    if result == nil then
        result = SearchStory(data, searchWords) and true or false
        searchResults[data] = result
    end
    return result
end

-- Forgets what the search found, for when the list changes.
function Search.ForgetResults()
    wipe(searchResults)
end

-- The quest the current search found in a story, and its chapter's place
-- among the story's chapters; nil when the story itself matched (or no
-- search is on).
function SM.GetStorySearchQuest(data)
    if not (searchWords and data) then return nil end
    local _, quest, chapterIndex = SearchStory(data, searchWords)
    return quest, chapterIndex
end
