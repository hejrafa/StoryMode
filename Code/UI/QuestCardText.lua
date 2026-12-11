local _, SM = ...
local L = SM.L

-- What a Legacy quest card (LegacyQuestCard.lua) says about its quest: the
-- objective, and the dungeon or raid it's done in. The story list's search
-- (StorySearch.lua) reads the same text.

-- The quest's objective line in the client's language, with the game's $
-- tokens filled in: Data/Forever/QuestText/<locale>.lua, which only the
-- matching client loads, or the English Data/Forever/ForeverQuestText.lua on
-- English clients.
local ENGLISH = { enUS = true, enGB = true }
local function GetQuestCardText(questID)
    if not questID then return nil end
    local text = SM.ForeverQuestTextLocalized and SM.ForeverQuestTextLocalized[questID]
    if not text and ENGLISH[GetLocale()] then
        text = SM.ForeverQuestText and SM.ForeverQuestText[questID]
    end
    if not text then return nil end
    text = SM.ApplyGenderTokens(text)
    text = text:gsub("%$%d+o[a-z]%s*", "")
    text = text:gsub("%$[Nn]", UnitName and UnitName("player") or "")
    text = text:gsub("%$[Cc]", UnitClass and (UnitClass("player")) or "")
    text = text:gsub("%$[Rr]", UnitRace and (UnitRace("player")) or "")
    text = text:gsub("%$[Bb]", " "):gsub("%s+", " ")
    -- A quest that only narrates wraps it in brackets in the quest log
    -- ("<It occurs to you that...>"); the card shows the words alone.
    local narration = text:match("^%s*<(.*)>%s*$")
    if narration and not narration:find("[<>]") then text = narration end
    return text
end

-- The objective a quest's card shows: its quest text, or for an item step
-- (quest.item), which has none, the objective the story's data writes. The
-- story search reads it too, so "pyron" finds Disharmony of Flame.
function SM.GetQuestCardObjectiveText(quest)
    if not quest then return nil end
    return GetQuestCardText(quest.id)
        or (quest.objective and SM.ApplyGenderTokens(quest.objective)) or nil
end

-- The game's own tag for a quest done in a dungeon or raid ("Dungeon",
-- "Raid", in the player's language) and the quest log's icon for it, or nil.
-- QuestInfo 81 is a dungeon; 62, 88 and 89 are raids.
local DUNGEON_ICON, RAID_ICON = "questlog-questtypeicon-dungeon", "questlog-questtypeicon-raid"
local INSTANCE_QUEST_TAGS = { [81] = DUNGEON_ICON, [62] = RAID_ICON, [88] = RAID_ICON, [89] = RAID_ICON }
-- A quest the game leaves untagged that still sends the player into a
-- dungeon or raid (the rogue's solo jobs for C) says so in the story data:
-- instance = "dungeon" or "raid". So does one the game tags wrong, and the
-- data wins: WoW Forever kept Season of Discovery's Raid tag on The Mad King,
-- though its Gnomeregan is a five-player dungeon. Its label is the client's
-- own word.
local DATA_INSTANCE_TAGS = {
    dungeon = { label = "LFG_TYPE_DUNGEON", fallback = "Dungeon", icon = DUNGEON_ICON },
    raid = { label = "LFG_TYPE_RAID", fallback = "Raid", icon = RAID_ICON },
}
-- The dungeon or raid a quest is done in, as its area ID, where Data/Forever/
-- ForeverQuestInstances.lua knows it (quest ID -> its area).
local function GetInstanceArea(quest)
    local areas = SM.ForeverQuestInstances
    if not (areas and quest) then return nil end
    for _, questID in ipairs(SM.GetQuestIDs(quest)) do
        if areas[questID] then return areas[questID] end
    end
    return quest.classicId and areas[quest.classicId] or nil
end
SM.GetQuestInstanceArea = GetInstanceArea

-- Where the quest's dungeon or raid is known, the card names it ("Uldaman")
-- in the client's language instead of saying "Dungeon", and the story list's
-- search finds the quest by it.
local function GetInstanceName(quest)
    if not (C_Map and C_Map.GetAreaInfo) then return nil end
    local area = GetInstanceArea(quest)
    local name = area and C_Map.GetAreaInfo(area)
    return name ~= "" and name or nil
end
SM.GetQuestInstanceName = GetInstanceName

local function GetInstanceQuestTag(quest)
    if not quest then return nil end
    local label, icon
    local tag = quest.instance and DATA_INSTANCE_TAGS[quest.instance]
    if tag then
        label, icon = _G[tag.label] or tag.fallback, tag.icon
    elseif C_QuestLog and C_QuestLog.GetQuestTagInfo then
        for _, questID in ipairs(SM.GetQuestIDs(quest)) do
            local info = C_QuestLog.GetQuestTagInfo(questID)
            if info and INSTANCE_QUEST_TAGS[info.tagID] and info.tagName and info.tagName ~= "" then
                label, icon = info.tagName, INSTANCE_QUEST_TAGS[info.tagID]
                break
            end
        end
    end
    if not label then return nil end
    -- A quest that opens a raid without taking place in it (Onyxia's
    -- attunement, attunement = true) says so; its tooltip names the raid.
    if quest.attunement then return L["Quest Status Attunement"], icon end
    return GetInstanceName(quest) or label, icon
end
SM.GetInstanceQuestTag = GetInstanceQuestTag
