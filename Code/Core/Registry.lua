local addonName, SM = ...
local L = SM.L

local categories = {
    { name = "Stories", displayName = L["Category Stories"], questlines = {} },
    { name = "Epic Stories", displayName = L["Category Epic Stories"], questlines = {} },
    { name = "Short Stories", displayName = L["Category Short Stories"], questlines = {} },
    { name = "Character Stories", displayName = L["Category Character Stories"], questlines = {} },
    { name = "Identity", displayName = string.format(L["Category Identity Format"], UnitRace("player"), UnitClass("player")), questlines = {} },
}

local allQuestlines = {}
local questlinesByID = {}
-- Every entry a quest ID (or name) has, in registration order: one quest can
-- have an entry per faction, race or starting city (Return to the Marsh has
-- four givers), and the lookups take the one for this character.
local questLookupByID = {}
local questLookupByName = {}

local function AddLookupEntry(lookup, key, entry)
    local entries = lookup[key]
    if not entries then
        entries = {}
        lookup[key] = entries
    end
    entries[#entries + 1] = entry
end
local questlineSortOrder = 0
local registryReady = false
local itemStepIDs = {}
local secretChapters = {}

local playerClass
local playerFaction
local playerRace

-- Stories are sorted by how many quests one character can do in them,
-- optional ones included, as the story's progress counts them (the longer
-- faction's path): Short Stories up to 9, Stories 10 to 29, Epic Stories 30
-- or more. The Retail stories keep their earlier places.
local contentRegistry = {
    { key = "ArugalData", category = "Stories" },
    { key = "ANewPlagueData", category = "Stories" },
    { key = "RaenesCleansingData", category = "Stories" },
    { key = "MissingDiplomatData", category = "Stories" },
    { key = "DarrowshireData", category = "Stories" },
    { key = "FallenHeroData", category = "Stories" },
    { key = "ScholomanceData", category = "Stories" },
    { key = "LinkenData", category = "Stories" },
    { key = "MissingCourierData", category = "Stories" },
    { key = "UldamanData", category = "Stories" },
    { key = "ShadyRestInnData", category = "Stories" },
    { key = "BattleOfHillsbradData", category = "Stories" },
    { key = "RheasLastEggData", category = "Stories" },
    { key = "RunasTheShamedData", category = "Stories" },
    { key = "MourningRiseData", category = "Stories" },
    { key = "GreenHillsData", category = "Stories" },
    { key = "NaralexData", category = "Stories" },
    { key = "PrincessMoiraData", category = "Stories" },
    { key = "HakkariTrailData", category = "Stories" },
    { key = "HiddenEnemiesData", category = "Stories" },
    { key = "GnomereganData", category = "Stories" },
    { key = "RazorfenData", category = "Stories" },
    { key = "TimbermawData", category = "Stories" },
    -- WoW Forever's own questlines (Data/Forever).
    { key = "ForeverAlcazPrisonData", category = "Stories" },
    { key = "ForeverDrownedCityData", category = "Stories" },
    { key = "ForeverExcavationSiteData", category = "Stories" },
    { key = "ForeverDragonmawWarData", category = "Stories" },
    { key = "ForeverBansheeChampionData", category = "Stories" },
    { key = "ForeverDawnWakerData", category = "Stories" },  -- a secret: hidden until the player finds a way in

    { key = "DefiasBrotherhoodData", category = "Epic Stories" },
    { key = "DuskwoodData", category = "Epic Stories" },
    { key = "ScarletCrusadeData", category = "Epic Stories" },
    { key = "DungeonSetTwoData", category = "Epic Stories" },
    { key = "ShiftingSandsData", category = "Epic Stories" },
    { key = "OnyxiaData", category = "Epic Stories" },
    { key = "FrozenThroneData", category = "Epic Stories" },
    { key = "JadeForestData", category = "Epic Stories" },
    { key = "DrustvarData", category = "Epic Stories" },
    { key = "SuramarData", category = "Epic Stories" },
    { key = "NazmirData", category = "Epic Stories" },
    { key = "RevendrethData", category = "Epic Stories" },
    { key = "BlueDragonflightData", category = "Epic Stories" },
    { key = "ForeverShendralasData", category = "Epic Stories" },
    { key = "ForeverAzsharaData", category = "Epic Stories" },
    { key = "ForeverMountHyjalData", category = "Epic Stories" },
    { key = "ForeverTaldramirData", category = "Epic Stories" },
    { key = "ForeverRivergladesData", category = "Epic Stories" },

    { key = "VeritistraszData", category = "Short Stories" },
    { key = "TeddiesAndTeaData", category = "Short Stories" },
    { key = "AlthalaxxData", category = "Short Stories" },
    { key = "ScytheOfEluneData", category = "Short Stories" },
    { key = "SavingYennikuData", category = "Short Stories" },
    { key = "MaraudonData", category = "Short Stories" },
    { key = "CortellosRiddleData", category = "Short Stories" },
    { key = "HoggerData", category = "Short Stories" },
    { key = "PoorOldBlanchyData", category = "Short Stories" },
    { key = "AgamandFamilyData", category = "Short Stories" },
    { key = "KingsTributeData", category = "Short Stories" },
    { key = "MankriksWifeData", category = "Short Stories" },
    { key = "NothingButTheTruthData", category = "Short Stories" },
    { key = "YetiData", category = "Short Stories" },
    { key = "MyzraelData", category = "Short Stories" },
    { key = "BlackfathomData", category = "Short Stories" },
    { key = "ThunderfuryData", category = "Short Stories" },
    -- WoW Forever's own questlines (Data/Forever).
    { key = "ForeverCozySleepingBagData", category = "Short Stories" },  -- a secret: hidden until the player finds a way in
    { key = "ForeverHighwayRobberyData", category = "Short Stories" },
    { key = "ForeverDalaranData", category = "Short Stories" },
    { key = "ForeverHallOfThanesData", category = "Short Stories" },
    { key = "ForeverStrahnbradData", category = "Short Stories" },
    { key = "ForeverMechanicalRomanceData", category = "Short Stories" },
    { key = "ForeverFallenSkyborneData", category = "Short Stories" },
    { key = "ForeverShapersTerraceData", category = "Short Stories" },

    { key = "SylvanasData", category = "Character Stories" },
    { key = "JainaData", category = "Character Stories" },
    { key = "LilianVossData", category = "Character Stories" },

    { key = "ClassicDruidQuestData", category = "Identity" },
    { key = "ClassicHunterQuestData", category = "Identity" },
    { key = "ClassicMageQuestData", category = "Identity" },
    { key = "ClassicPaladinQuestData", category = "Identity" },
    { key = "ClassicPriestQuestData", category = "Identity" },
    { key = "ClassicRogueQuestData", category = "Identity" },
    { key = "ClassicShamanQuestData", category = "Identity" },
    { key = "ClassicWarlockQuestData", category = "Identity" },
    { key = "ClassicWarriorQuestData", category = "Identity" },
    { key = "DeathKnightCampaignData", category = "Identity" },
    { key = "DemonHunterCampaignData", category = "Identity" },
    { key = "DruidCampaignData", category = "Identity" },
    { key = "HunterCampaignData", category = "Identity" },
    { key = "MageCampaignData", category = "Identity" },
    { key = "MonkCampaignData", category = "Identity" },
    { key = "PaladinCampaignData", category = "Identity" },
    { key = "PriestCampaignData", category = "Identity" },
    { key = "RogueCampaignData", category = "Identity" },
    { key = "ShamanCampaignData", category = "Identity" },
    { key = "WarlockCampaignData", category = "Identity" },
    { key = "WarriorCampaignData", category = "Identity" },
    { key = "ForsakenHeritageData", category = "Identity" },
    { key = "BloodElfHeritageData", category = "Identity" },
    { key = "GoblinHeritageData", category = "Identity" },
    { key = "TrollHeritageData", category = "Identity" },
    { key = "OrcHeritageData", category = "Identity" },
    { key = "TaurenHeritageData", category = "Identity" },
    { key = "HumanHeritageData", category = "Identity" },
    { key = "DwarfHeritageData", category = "Identity" },
    { key = "GnomeHeritageData", category = "Identity" },
    { key = "NightElfHeritageData", category = "Identity" },
    { key = "WorgenHeritageData", category = "Identity" },
    { key = "DraeneiHeritageData", category = "Identity" },
    { key = "PandarenHeritageData", category = "Identity" },
    { key = "DarkIronHeritageData", category = "Identity" },
    { key = "ForeverZephrasIsleData", category = "Identity" },  -- the Skyborne's starting story
    -- Profession stories: shown to characters who know the profession.
    { key = "ClassicBlacksmithingData", category = "Identity" },
    { key = "ClassicEngineeringData", category = "Identity" },
    { key = "ClassicLeatherworkingData", category = "Identity" },
}

local function GetContentRegistryData(entry)
    local data = entry and SM[entry.key]
    if data then
        data.category = entry.category
    end
    return data
end

local function ForEachContentRegistryData(callback)
    for _, entry in ipairs(contentRegistry) do
        local data = GetContentRegistryData(entry)
        if data then callback(data, entry) end
    end
end

SM.ForEachContentData = ForEachContentRegistryData

local function RefreshPlayerContext()
    local raceName
    local className
    raceName, playerRace = UnitRace("player")
    className, playerClass = UnitClass("player")
    playerFaction = UnitFactionGroup("player")
    if raceName and className and categories[5] then
        categories[5].displayName = string.format(L["Category Identity Format"], raceName, className)
    end
end

local function SlugifyQuestlineID(text)
    text = tostring(text or ""):lower()
    text = text:gsub("[^a-z0-9]+", "-")
    text = text:gsub("^-+", ""):gsub("-+$", "")
    return text ~= "" and text or "story"
end

local function EnsureUniqueQuestlineID(data)
    local baseID = data.id or data.storyID or SlugifyQuestlineID(data.title or data.achievementName)
    local id = baseID
    local suffix = 2
    while questlinesByID[id] and questlinesByID[id] ~= data do
        id = baseID .. "-" .. suffix
        suffix = suffix + 1
    end
    data.id = id
    questlinesByID[id] = data
end

local function AssignStableQuestlineID(data)
    if data and not data.id and not data.storyID then
        data.id = SlugifyQuestlineID(data.title or data.achievementName)
    end
end

local function NormalizeQuestlineData(data)
    if not data or data._storyModeNormalized then return end
    EnsureUniqueQuestlineID(data)
    local chapters = SM.GetAllChapters(data, true)
    for chapterIndex, ch in ipairs(chapters) do
        if ch.revealedBy or ch.revealedByItems then
            secretChapters[#secretChapters + 1] = { story = data, chapter = ch }
            for _, itemID in ipairs(ch.revealedByItems or {}) do itemStepIDs[itemID] = true end
        end
        ch._story = data
        ch._storyID = data.id
        ch._chapterIndex = chapterIndex
        ch._chapterKey = ch.chapter or tostring(chapterIndex)
        if ch.quests then
            for questIndex, q in ipairs(ch.quests) do
                q._story = data
                q._storyID = data.id
                q._chapter = ch
                q._chapterIndex = chapterIndex
                q._questIndex = questIndex
                q._questIDs = SM.GetQuestIDs(q)
                for _, questID in ipairs(q._questIDs) do
                    AddLookupEntry(questLookupByID, questID, { story = data, quest = q, chapter = ch })
                end
                if q.name and q.name ~= "" then
                    AddLookupEntry(questLookupByName, q.name, { story = data, quest = q, chapter = ch })
                end
                if q.item then itemStepIDs[q.item] = true end
            end
        end
    end
    data._storyModeNormalized = true
end

-- The items that registered stories use as steps (q.item), for the bag
-- watch in Events.lua.
function SM.GetItemStepIDs()
    return itemStepIDs
end

-- The secret chapters in registered stories ({ story, chapter }), found or
-- not, for the announcement when one is found (Events.lua).
function SM.GetSecretChapters()
    return secretChapters
end

-- Whether a story holds anything for this character. The class stories mix
-- lines for many race and class pairs across clients (WoW Forever adds
-- Forsaken paladins and dwarf shamans), so a pair with none of them, such as
-- a TBC blood elf paladin, would otherwise get an empty story.
local function HasContentForPlayer(data)
    if not (data.prereqs or data.chapters or data.insurrection) then return true end
    for _, section in ipairs({ data.prereqs or {}, data.chapters or {}, data.insurrection or {} }) do
        for _, ch in ipairs(section) do
            if SM.IsContentAvailableForClient(ch) and (not ch.faction or ch.faction == playerFaction) then
                if ch.loreOnly or ch.replayable or not ch.quests then return true end
                for _, q in ipairs(ch.quests) do
                    if SM.IsQuestForPlayer(q) and not SM.LacksQuestProfession(q) then return true end
                end
            end
        end
    end
    return false
end

-- A secret story stays out of the list until the player has found a way in
-- (SM.IsRevealed, Progress.lua).
local function IsQuestlineRevealed(data)
    return SM.IsRevealed(data)
end

local function CanShowQuestline(data)
    RefreshPlayerContext()
    if not data then return false end
    if not SM.IsContentAvailableForClient(data) then return false end
    if data.class and data.class ~= playerClass then return false end
    if data.faction and data.faction ~= playerFaction then return false end
    if data.race and data.race ~= playerRace then return false end
    if data.profession and not SM.PlayerHasProfession(data.profession) then return false end
    if not IsQuestlineRevealed(data) then return false end
    return HasContentForPlayer(data)
end

local registeredQuestlines = {}

local function RegisterQuestline(data, categoryName)
    if registeredQuestlines[data] then return end
    registeredQuestlines[data] = true
    NormalizeQuestlineData(data)
    questlineSortOrder = questlineSortOrder + 1
    data._storyModeSortOrder = questlineSortOrder
    allQuestlines[#allQuestlines + 1] = data
    for _, cat in ipairs(categories) do
        if cat.name == categoryName then
            cat.questlines[#cat.questlines + 1] = data
            break
        end
    end
end

local function GetQuestlineSortLevel(data)
    return SM.GetRecommendedLevelMinimum(data) or math.huge
end

local function SortQuestlineCategories()
    for _, cat in ipairs(categories) do
        if cat.questlines and #cat.questlines > 1 then
            table.sort(cat.questlines, function(a, b)
                local aLevel = GetQuestlineSortLevel(a)
                local bLevel = GetQuestlineSortLevel(b)
                if aLevel ~= bLevel then
                    return aLevel < bLevel
                end
                return (a._storyModeSortOrder or 0) < (b._storyModeSortOrder or 0)
            end)
        end
    end
end

function SM.GetQuestlineZoneText(data)
    RefreshPlayerContext()
    if not data then return "" end
    -- Where each race's first quests differ, the line starts where this
    -- character's do (zoneByRace, by race file): Classic and WoW Forever's
    -- story cards show only that first zone.
    if data.zoneByRace then
        local raceZone = data.zoneByRace[playerRace]
        if raceZone and raceZone ~= "" then return raceZone end
    end
    if data.zoneByFaction then
        local factionZone = data.zoneByFaction[playerFaction]
        if factionZone and factionZone ~= "" then return factionZone end
    end
    return data.zone or ""
end

function SM.GetQuestlineByID(id)
    return id and questlinesByID[id] or nil
end

function SM.GetAllQuestlines()
    return allQuestlines
end

function SM.GetQuestlineCategories()
    return categories
end

local function IsLookupVisible(match)
    if not match then return false end
    return SM.IsQuestForPlayer(match.quest) and not SM.ShouldHideQuest(match.quest)
end

-- The character's entry among a key's entries. When several fit, the last
-- registered wins, as it did when each key held a single entry.
local function FindVisibleEntry(entries)
    if not entries then return nil end
    for i = #entries, 1, -1 do
        local match = entries[i]
        if IsLookupVisible(match) then
            return match.story, match.quest, match.chapter
        end
    end
    return nil
end

function SM.FindQuestStory(questID)
    if not questID then return nil end
    return FindVisibleEntry(questLookupByID[questID])
end

function SM.FindQuestStoryByName(questName)
    if not questName or questName == "" then return nil end
    return FindVisibleEntry(questLookupByName[questName])
end

function SM.LocalizeContentRegistry()
    ForEachContentRegistryData(function(data)
        AssignStableQuestlineID(data)
        SM.ApplyClientQuestIDs(data)
        SM.LocalizeContentData(data)
    end)
end

function SM.RegisterQuestlines()
    if registryReady then return end
    RefreshPlayerContext()
    if not (playerClass and playerFaction and playerRace) then return end

    ForEachContentRegistryData(function(data, entry)
        if CanShowQuestline(data) then
            RegisterQuestline(data, data.category or entry.category)
        end
    end)

    SortQuestlineCategories()
    registryReady = true
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
end

function SM.IsQuestlineRegistryReady()
    return registryReady
end

-- Stories that can join the list while playing: a profession story once the
-- character knows the profession (the skill list can also arrive after
-- login), a secret story once its way in is found. Events.lua calls this on
-- SKILL_LINES_CHANGED, QUEST_ACCEPTED, QUEST_TURNED_IN and bag changes.
-- Returns the stories it added, or nil.
function SM.RegisterLateQuestlines()
    if not registryReady then return nil end
    local added
    ForEachContentRegistryData(function(data, entry)
        if (data.profession or data.revealedBy or data.revealedByItems)
            and not registeredQuestlines[data] and CanShowQuestline(data) then
            RegisterQuestline(data, data.category or entry.category)
            added = added or {}
            added[#added + 1] = data
        end
    end)
    if added then
        SortQuestlineCategories()
        if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    end
    return added
end

SM.LocalizeContentRegistry()
