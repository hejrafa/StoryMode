local _, SM = ...
local L = SM.L
local SMTooltip = SM.Tooltip
local C_BODY = SM.UIColors.body
local MapButtonTemplate, SetUpMapButton, SetClickScript = SM.MapButtonTemplate, SM.SetUpMapButton, SM.SetMapClickScript

-- A chapter's quest cards: the Classic and retail card, and the tooltip and
-- clicks it shares with WoW Forever's Legacy card (LegacyQuestCard.lua).

local QCARD_H = 44 + 8

function SM.CreateQuestCard(parent)
    if SM.ForeverWindow then
        local card = SM.CreateLegacyQuestCard(parent)
        SM.AttachQuestCardScripts(card)
        return card
    end
    local template, opensMap = MapButtonTemplate((SM.IsMainlineClient()) and nil or "BackdropTemplate")
    local card = CreateFrame("Button", nil, parent, template)
    if opensMap then SetUpMapButton(card) end
    card:EnableMouse(true)
    card:SetHeight(QCARD_H)
    if SM.IsClassicClient() then
        SM.ApplyClassicCardBackdrop(card, 0.18, 0.50)
    end

    -- Housing endeavor-style card background
    local bg = card:CreateTexture(nil, "BACKGROUND")
    if SM.IsMainlineClient() then
        bg:SetAtlas("housing-dashboard-initiatives-tasks-listitem-bg", false)
    else
        SM.ClearCardFillTexture(bg)
    end
    bg:SetAllPoints()
    card.bg = bg
    if SM.IsClassicClient() then
        card.shade = SM.CreateInsetCardShade(card, 0.38)
    end

    local cardMask = card:CreateMaskTexture()
    cardMask:SetTexture("Interface/Buttons/WHITE8x8")
    cardMask:SetPoint("TOPLEFT", card, "TOPLEFT", 2, -2)
    cardMask:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -2, 2)
    bg:AddMaskTexture(cardMask)
    card.bgMask = cardMask

    -- Hover highlight
    if SM.IsMainlineClient() then
        card:SetHighlightAtlas("housing-dashboard-initiatives-tasks-listitem-bg")
        card:GetHighlightTexture():SetAllPoints()
        card:GetHighlightTexture():SetAlpha(0.3)
    else
        SM.SetSubtleCardHover(card)
    end
    if card:GetHighlightTexture() then
        card:GetHighlightTexture():AddMaskTexture(cardMask)
    end

    -- Status icon (always 14x14 for consistent text alignment)
    local ICON_LEFT = 10
    local TEXT_LEFT = ICON_LEFT + 14 + 8  -- icon width + gap
    local icon = card:CreateTexture(nil, "ARTWORK")
    icon:SetSize(14, 14)
    icon:SetPoint("LEFT", card, "LEFT", ICON_LEFT, 0)
    card.icon = icon

    -- Quest name (top line)
    local title = SM.NoShadow(card:CreateFontString(nil, "ARTWORK", "GameFontNormal"))
    title:SetPoint("LEFT", card, "LEFT", TEXT_LEFT, 0)
    title:SetPoint("RIGHT", card, "RIGHT", -10, 0)
    title:SetPoint("BOTTOM", card, "CENTER", 0, 1)
    title:SetJustifyH("LEFT")
    title:SetJustifyV("BOTTOM")
    title:SetWordWrap(false)
    card.title = title

    -- NPC name (bottom line, same left edge as title)
    local npcLabel = SM.NoShadow(card:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"))
    npcLabel:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
    npcLabel:SetPoint("RIGHT", card, "RIGHT", -10, 0)
    npcLabel:SetJustifyH("LEFT")
    npcLabel:SetWordWrap(false)
    card.npcLabel = npcLabel

    SM.AttachQuestCardScripts(card)
    return card
end

-- Tooltip, chat link and tracking clicks, shared by both card styles. A
-- Legacy card opens on a click instead, and tracks from its own button.
function SM.AttachQuestCardScripts(card)
    -- Tooltip (QuestCardTooltip.lua) — refreshes in place when Blizzard finishes
    -- loading quest data. An open Legacy card already shows all of it.
    card:SetScript("OnEnter", function(self)
        if self.undiscovered then
            SMTooltip:SetOwner(self, "ANCHOR_RIGHT")
            SMTooltip:ClearLines()
            SMTooltip:AddLine(L["Quest Undiscovered Title"], 1, 1, 1)
            SMTooltip:AddLine(L["Quest Undiscovered Text"], C_BODY[1], C_BODY[2], C_BODY[3], true)
            SMTooltip:Show()
            return
        end
        if not self.questID or self.expanded then return end
        SM.ShowQuestCardTooltip(self)
    end)
    card:SetScript("OnLeave", function(self)
        SM.HideQuestCardTooltip(self)
    end)
    SetClickScript(card, function(self, button)
        if not self.questEntry or self.undiscovered then return end

        local questName = self.tooltipTitle or self.questEntry.name or L["Quest"]
        if button == "LeftButton" and IsShiftKeyDown() and SM.InsertQuestChatLink(self.questEntry, self.questID, questName) then
            return
        end
        if self.isLegacyCard and self.expandable then
            SM.ToggleLegacyQuestCard(self)
            return
        end

        local questText = SM.GetQuestChatLink(self.questEntry, questName)
        if self.questCompleteForClick or SM.IsQuestEntryComplete(self.questEntry) then
            local storyFrame = SM.GetStoryModeFrame and SM.GetStoryModeFrame()
            if storyFrame then storyFrame:Hide() end
            print(L["Addon Prefix"] .. string.format(L["Quest Click Complete Format"], questText))
            return
        end

        if self.tooltipRequirement then
            local storyFrame = SM.GetStoryModeFrame and SM.GetStoryModeFrame()
            if storyFrame then storyFrame:Hide() end
            print(L["Addon Prefix"] .. self.tooltipRequirement)
            return
        end

        SM.ExecuteTrackButton(self.storyData, self.questEntry, self)
    end)
end
