local _, SM = ...
local L = SM.L
local SMTooltip = SM.Tooltip
local C_BODY = SM.UIColors.body
local C_DIM = SM.UIColors.dim

-- A quest card's tooltip, for both card styles. It refreshes in place while
-- the mouse stays on the card: when Blizzard finishes loading the quest's
-- data, and when the quest log changes.

local activeQuestTooltipCard = nil
local questTooltipRefreshToken = 0

local function IsQuestTooltipDataCached(questID)
    if questID and C_QuestLog and C_QuestLog.IsQuestDataCached then
        local ok, cached = pcall(C_QuestLog.IsQuestDataCached, questID)
        if ok then return cached and true or false end
    end
    return nil
end

local function QuestCardHasQuestID(card, questID)
    if not (card and questID) then return false end
    if card.questID == questID then return true end
    if card.questEntry and SM.GetQuestIDs then
        for _, id in ipairs(SM.GetQuestIDs(card.questEntry)) do
            if id == questID then return true end
        end
    end
    return false
end

local function IsQuestTooltipCardActive(card)
    return card
        and activeQuestTooltipCard == card
        and card:IsShown()
        and card:IsMouseOver()
end

local function QueueQuestTooltipRefresh(card, delay)
    if not (C_Timer and C_Timer.After) then return end
    questTooltipRefreshToken = questTooltipRefreshToken + 1
    local token = questTooltipRefreshToken
    C_Timer.After(delay or 0, function()
        if token ~= questTooltipRefreshToken then return end
        if SM.RefreshQuestCardTooltip and IsQuestTooltipCardActive(card) then
            SM.RefreshQuestCardTooltip(card, false)
        end
    end)
end

local function EnsureQuestTooltipEvents()
    if SM.questTooltipEventFrame then return end

    SM.questTooltipEventFrame = CreateFrame("Frame")
    SM.questTooltipEventFrame:RegisterEvent("QUEST_LOG_UPDATE")
    if C_QuestLog and C_QuestLog.RequestLoadQuestByID then
        pcall(SM.questTooltipEventFrame.RegisterEvent, SM.questTooltipEventFrame, "QUEST_DATA_LOAD_RESULT")
    end

    SM.questTooltipEventFrame:SetScript("OnEvent", function(_, event, questID, success)
        local card = activeQuestTooltipCard
        if not IsQuestTooltipCardActive(card) then return end

        if event == "QUEST_DATA_LOAD_RESULT" then
            if not success or not QuestCardHasQuestID(card, questID) then return end
            QueueQuestTooltipRefresh(card, 0)
        elseif event == "QUEST_LOG_UPDATE" then
            QueueQuestTooltipRefresh(card, 0.05)
        end
    end)
end

local function RequestQuestTooltipData(card)
    local questID = card and card.questID
    if not (questID and C_QuestLog and C_QuestLog.RequestLoadQuestByID) then
        return false
    end

    EnsureQuestTooltipEvents()
    local ok = pcall(C_QuestLog.RequestLoadQuestByID, questID)
    if ok then
        QueueQuestTooltipRefresh(card, 0.35)
    end
    return ok
end

function SM.RefreshQuestCardTooltip(card, requestQuestData)
    if not (card and card.questID) then return end

    local questDataCached = IsQuestTooltipDataCached(card.questID)
    local requestedQuestData = requestQuestData and RequestQuestTooltipData(card) or false

    SMTooltip:SetOwner(card, "ANCHOR_RIGHT")
    SMTooltip:ClearLines()

    local qName = (QuestUtils_GetQuestName and QuestUtils_GetQuestName(card.questID)) or card.tooltipTitle or ""
    SMTooltip:AddLine(qName, 1, 1, 1)

    if card.tooltipNPC then
        SMTooltip:AddLine(card.tooltipNPC, C_BODY[1], C_BODY[2], C_BODY[3])
    end
    -- A dungeon or raid quest names its instance, with the quest log's icon:
    -- the card's corner shows the date instead once the quest is done.
    if card.tooltipInstance then
        SMTooltip:AddLine(card.tooltipInstance, C_BODY[1], C_BODY[2], C_BODY[3])
    end

    -- Objectives are only useful for active, incomplete quests. Completed
    -- quests no longer keep live counters, which makes old objective lines stale.
    local qComplete = card.questCompleteForClick or SM.IsQuestComplete(card.questID)
    local hasObjectives = false
    -- In Explorer mode the next quest names its giver, not what they'll ask.
    if not qComplete and not card.offerOnly then
        local objectives = SM.GetQuestObjectives(card.questID)
        if objectives and #objectives > 0 then
            SMTooltip:AddLine(" ")
            for _, obj in ipairs(objectives) do
                if obj.text and obj.text ~= "" then
                    hasObjectives = true
                    if obj.finished then
                        SMTooltip:AddLine(obj.text, 0.45, 0.90, 0.35, true)
                    else
                        SMTooltip:AddLine(obj.text, 0.9, 0.9, 0.9, true)
                    end
                end
            end
        end

        if requestedQuestData and questDataCached ~= true and not hasObjectives then
            SMTooltip:AddLine(" ")
            SMTooltip:AddLine(L["Quest Tooltip Loading"], C_DIM[1], C_DIM[2], C_DIM[3], true)
        end
    end

    if card.tooltipStatus then
        SMTooltip:AddLine(" ")
        SMTooltip:AddLine(card.tooltipStatus)
    end
    if card.tooltipRequirement then
        SMTooltip:AddLine(card.tooltipRequirement, 1.0, 0.82, 0.35, true)
    end

    SMTooltip:Show()
end

-- The mouse moved onto a card.
function SM.ShowQuestCardTooltip(card)
    activeQuestTooltipCard = card
    EnsureQuestTooltipEvents()
    SM.RefreshQuestCardTooltip(card, true)
end

-- The mouse left a card.
function SM.HideQuestCardTooltip(card)
    if activeQuestTooltipCard == card then
        activeQuestTooltipCard = nil
        questTooltipRefreshToken = questTooltipRefreshToken + 1
    end
    SMTooltip:Hide()
end
