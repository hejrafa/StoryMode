local _, SM = ...
local L = SM.L
local SMTooltip = SM.Tooltip
local C_GOLD = SM.UIColors.gold
local MapButtonTemplate, SetUpMapButton, SetClickScript = SM.MapButtonTemplate, SM.SetUpMapButton, SM.SetMapClickScript
local GetInstanceName, GetInstanceQuestTag = SM.GetQuestInstanceName, SM.GetInstanceQuestTag

-- WoW Forever: quest cards are the Legacy window's challenge cards
-- (LegacyChallengeTemplate), at its size and with its state art. A finished
-- quest is a brown card with a brown ribbon; any other is dimmed, as an
-- unfinished challenge is: a dark card and ribbon, grey text, grey portrait.
--
-- A quest with two or more objectives gets Legacy's plus/minus, and clicking
-- its card opens it, as on the Legacy page. The open card is the selected
-- one: gold outline and full colour, the whole objective text, the quest's
-- objectives two to a row on Legacy's criteria bars, and who gives the
-- quest, with a button to track it. One card is open at a time. Any other
-- card stays plain and tracks its quest when clicked. Field names match the
-- usual card, so the tooltip and chat link code in QuestCard.lua works for both.
SM.LegacyQuestCardWidth, SM.LegacyQuestCardHeight = 516, 122
SM.LegacyQuestCardGap = 5

local LEGACY = {
    card = "Legacy-Challenge-Cards",
    cardDim = "Legacy-Challenge-Cards-Disable",
    top = "Legacy-Challenge-Cards-tiled-top",
    topDim = "Legacy-Challenge-Cards-tiled-top-Disable",
    middle = "Legacy-Challenge-Cards-tiled-vertical",
    middleDim = "Legacy-Challenge-Cards-tiled-vertical-Disable",
    bottom = "Legacy-Challenge-Cards-tiled-bottom",
    bottomDim = "Legacy-Challenge-Cards-tiled-bottom-disable",
    selected = "Legacy-Challenge-Cards-selected",
    ribbon = "Legacy-Challenge-Cards-Ribbon-Brown",
    ribbonDim = "Legacy-Challenge-Cards-Ribbon-Brown-disable",
    ribbonAccount = "Legacy-Challenge-Cards-Ribbon-Blue",          -- an account-wide challenge's
    ribbonAccountDim = "Legacy-Challenge-Cards-Ribbon-Blue-Disable",
    iconFrame = "Legacy-Tree-Frame-icon-frame",
    iconMask = "UI-Frame-IconMask",
    statusBackground = "Legacy-Challenge-Cards-Date-BG",
    check = "worldquest-tracker-checkmark",
    criteria = "Legacy-Challenge-Cards-Bar",
    plus = "128-redbutton-plus",
    minus = "128-redbutton-minus",
    shield = "Legacy-Tree-Frame-Points-icon",
}
local UNDISCOVERED_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
-- An item's icon from the game's item data, which needs no item cache.
local GetItemIconByID = (C_Item and C_Item.GetItemIconByID) or GetItemIcon

-- Offsets from the Legacy card (Blizzard_LegacyChallengeButton.lua and
-- LegacyChallengeTemplate), from the card's top left.
local CARD = {
    descriptionX = 77,        -- the ribbon's left (5) + 72
    descriptionXOpenable = 100, -- 5 + 95, right of the plus/minus
    descriptionTop = 52,      -- below the ribbon: 4 + 46 + 2
    descriptionRight = 496,   -- rowInset short of the right edge, like the objective rows (Legacy's shield sits here)
    challengeDescriptionWidth = 400, -- a challenge's, as Legacy's (LEGACY_CHALLENGE_BASE_DESCRIPTION_WIDTH)
    collapsedLines = 3,
    objectivesGap = 23,       -- from the description to the first row
    rowHeight = 30,
    rowGapX = 10,
    rowGapY = 5,
    rowInset = 20,
    footerGap = 12,
    footerHeight = 26,  -- the red button's height (ForeverWindow.CreateRedButton)
    bottom = 16,
    outlineEdge = 12,         -- rows of the outline art that keep their size
}
local WHITE = { 1, 1, 1 }
local GRAY = { 0.5, 0.5, 0.5 }
local REQUIREMENT = { 1.0, 0.82, 0.35 }

-- A turn-in day the way Legacy writes a challenge's date (13/11/26 or
-- 11/13/26, by the client's region).
local function FormatTurnInDate(stamp)
    local day = date("*t", stamp)
    if FormatShortDate then return FormatShortDate(day.day, day.month, day.year % 100) end
    return string.format("%d/%d/%02d", day.day, day.month, day.year % 100)
end

-- Who gives the quest and where, from the story data.
local function GetQuestGiverText(data, quest)
    local npc = quest and quest.npc or ""
    local location = quest and (quest.location
        or (data and data.npcLocations and data.npcLocations[quest.npc] and data.npcLocations[quest.npc].location))
    if location and location ~= "" then
        -- Class quest lines already name the giver in their location
        -- ("Myrokos Silentform, Ravenholdt Manor, Alterac Mountains").
        -- A place on its own starts the line, so it gets a capital.
        if npc == "" then return SM.CapitalizeFirst(location) end
        if location:sub(1, #npc) == npc then return location end
        return npc .. ", " .. location
    end
    return npc
end

-- The selected outline is a thin gold frame with round corners. An open card
-- is taller than the art, so the outline is drawn in three slices: the top
-- and bottom rows keep their size and only the straight sides stretch.
local function CreateOutline(card, layer, alpha)
    local info = C_Texture.GetAtlasInfo(LEGACY.selected)
    local file = info and (info.file or info.filename)
    local outline = {}
    if not (file and info.height and info.height > 0) then
        local whole = card:CreateTexture(nil, layer)
        whole:SetAllPoints()
        SM.ForeverWindow.SetAtlas(whole, LEGACY.selected)
        whole:SetAlpha(alpha)
        outline[1] = whole
        return outline
    end
    local left, right = info.leftTexCoord, info.rightTexCoord
    local top, bottom = info.topTexCoord, info.bottomTexCoord
    local edge = (bottom - top) * CARD.outlineEdge / info.height
    local slices = {
        { "TOPLEFT", "TOPRIGHT", top, top + edge },
        { "BOTTOMLEFT", "BOTTOMRIGHT", bottom - edge, bottom },
    }
    for i, slice in ipairs(slices) do
        local tex = card:CreateTexture(nil, layer)
        tex:SetTexture(file)
        tex:SetTexCoord(left, right, slice[3], slice[4])
        tex:SetHeight(CARD.outlineEdge)
        tex:SetPoint(slice[1])
        tex:SetPoint(slice[2])
        tex:SetAlpha(alpha)
        outline[i] = tex
    end
    local sides = card:CreateTexture(nil, layer)
    sides:SetTexture(file)
    sides:SetTexCoord(left, right, top + edge, bottom - edge)
    sides:SetPoint("TOPLEFT", outline[1], "BOTTOMLEFT")
    sides:SetPoint("BOTTOMRIGHT", outline[2], "TOPRIGHT")
    sides:SetAlpha(alpha)
    outline[3] = sides
    return outline
end

local function SetOutlineShown(outline, shown)
    for _, tex in ipairs(outline) do tex:SetShown(shown) end
end

-- One objective on Legacy's criteria bar (LegacyChallengeCriteriaTemplate).
local function CreateObjectiveRow(card)
    local SetAtlas = SM.ForeverWindow.SetAtlas
    local row = CreateFrame("Frame", nil, card)
    row:SetHeight(CARD.rowHeight)
    row.background = row:CreateTexture(nil, "BACKGROUND")
    row.background:SetAllPoints()
    SetAtlas(row.background, LEGACY.criteria)
    row.check = row:CreateTexture(nil, "ARTWORK")
    SetAtlas(row.check, LEGACY.check, true)
    row.check:SetScale(0.4)
    row.check:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.text = row:CreateFontString(nil, "ARTWORK", "SystemFont_Small2")
    row.text:SetPoint("LEFT", row, "LEFT", 6, 0)
    row.text:SetJustifyH("LEFT")
    row.text:SetMaxLines(2)
    return row
end

-- Which card is open, by its quest, so it stays open while the chapter
-- lays itself out again.
local expandedQuest, expandedCard
local legacyCards = {}

local function RelayoutChapter()
    if SM.LayoutSelectedChapter then SM.LayoutSelectedChapter() end
end

local function AnyLegacyCardVisible()
    for _, card in ipairs(legacyCards) do
        if card:IsVisible() then return true end
    end
    return false
end

-- Quests the game had to load, and live counts on the open card, lay the
-- chapter out again. Several events in a row cause one layout.
local loadingObjectives = {}
local cardEvents
local function EnsureCardEvents()
    if cardEvents then return end
    cardEvents = CreateFrame("Frame")
    cardEvents:RegisterEvent("QUEST_LOG_UPDATE")
    pcall(cardEvents.RegisterEvent, cardEvents, "QUEST_DATA_LOAD_RESULT")
    local queued = false
    cardEvents:SetScript("OnEvent", function(_, event, questID)
        if event == "QUEST_DATA_LOAD_RESULT" then
            if not loadingObjectives[questID] then return end
            loadingObjectives[questID] = nil
        else
            local card = expandedCard
            if not (card and card.expanded and card.liveObjectives and card:IsVisible()) then return end
        end
        if queued or not AnyLegacyCardVisible() then return end
        queued = true
        C_Timer.After(0.2, function()
            queued = false
            if AnyLegacyCardVisible() then RelayoutChapter() end
        end)
    end)
end

-- The quest's objectives. A quest in the log has live counts; a turned-in
-- quest keeps none, so its counts show full. The game may need to load a
-- quest first: it's asked once, and the chapter lays itself out again when
-- the data arrives.
local requestedObjectives = {}
local function GetCardObjectives(card, done)
    local inLog, activeID = SM.IsQuestEntryInLog(card.questEntry)
    local questID = activeID or card.questID
    local list = {}
    local objectives = questID and SM.GetQuestObjectives(questID)
    for _, objective in ipairs(type(objectives) == "table" and objectives or {}) do
        local text = objective.text
        if text and text ~= "" then
            local finished = objective.finished and true or false
            if done then
                text = text:gsub("(%d+)%s*/%s*(%d+)", "%2/%2")
                finished = true
            end
            list[#list + 1] = { text = text, finished = finished }
        end
    end
    card.liveObjectives = inLog
    if #list == 0 and questID and not requestedObjectives[questID]
        and C_QuestLog and C_QuestLog.RequestLoadQuestByID then
        requestedObjectives[questID] = true
        if pcall(C_QuestLog.RequestLoadQuestByID, questID) then
            loadingObjectives[questID] = true
            EnsureCardEvents()
        end
    end
    return list
end

local function LayoutObjectives(card, list, top)
    local width = SM.LegacyQuestCardWidth - 2 * CARD.rowInset
    local cellWidth = (width - CARD.rowGapX) / 2
    local numRows = math.ceil(#list / 2)
    for i, objective in ipairs(list) do
        local row = card.rows[i] or CreateObjectiveRow(card)
        card.rows[i] = row
        local line = math.floor((i - 1) / 2)
        local y = -(top + line * (CARD.rowHeight + CARD.rowGapY))
        row:ClearAllPoints()
        -- Two to a row; a lone objective takes the left half, as the first
        -- of a pair would.
        row:SetWidth(cellWidth)
        if i % 2 == 1 then
            row:SetPoint("TOPLEFT", card, "TOPLEFT", CARD.rowInset, y)
        else
            row:SetPoint("TOPRIGHT", card, "TOPRIGHT", -CARD.rowInset, y)
        end
        row.text:SetWidth(row:GetWidth() - 30)
        row.text:SetText(objective.text)
        local color = objective.finished and WHITE or GRAY
        row.text:SetTextColor(color[1], color[2], color[3])
        row.check:SetShown(objective.finished)
        row:Show()
    end
    for i = #list + 1, #card.rows do card.rows[i]:Hide() end
    if numRows == 0 then return 0 end
    return numRows * CARD.rowHeight + (numRows - 1) * CARD.rowGapY
end

-- The quest a search found (SM.SelectStory): its card keeps the open card's
-- outline, and flashes and scrolls into view the first time it's laid out.
local highlightedQuest, highlightPending

function SM.HighlightQuestCard(quest)
    highlightedQuest, highlightPending = quest, quest ~= nil
end

local function ScrollCardIntoView(card)
    local ui = SM.DetailUI
    local scroll, child = ui and ui.detailScroll, ui and ui.detailChild
    if not (scroll and child) then return end
    -- After the chapter has placed its cards and sized the page.
    C_Timer.After(0.05, function()
        if not card:IsVisible() then return end
        local childTop, cardTop, cardBottom = child:GetTop(), card:GetTop(), card:GetBottom()
        if not (childTop and cardTop and cardBottom) then return end
        local top, bottom = childTop - cardTop, childTop - cardBottom
        local view, current = scroll:GetHeight(), scroll:GetVerticalScroll()
        if top >= current and bottom <= current + view then return end
        local target = top - math.max(0, (view - (bottom - top)) / 2)
        scroll:SetVerticalScroll(math.max(0, math.min(target, scroll:GetVerticalScrollRange())))
    end)
end

-- Only a card with two or more objectives opens; any other stays a plain
-- card that tracks its quest when clicked.
function SM.ToggleLegacyQuestCard(card)
    highlightedQuest = nil
    expandedQuest = (expandedQuest ~= card.questEntry) and card.questEntry or nil
    SMTooltip:Hide()
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    RelayoutChapter()
end

-- The open card's middle runs from 10 below the top to 10 above the bottom,
-- as in Legacy, but as whole copies of the tile with the last one cut short
-- rather than the texture's wrap mode: the high-res tile sits in a file 4 rows
-- taller than it, and the wrap repeats those empty rows as a black line
-- across the card every tile.
local MIDDLE_INSET = 10
local function LayoutMiddle(card, atlas, height)
    local tiles = card.middleTiles
    local used = 0
    if atlas then
        local info = C_Texture.GetAtlasInfo(atlas)
        local tileH = (info and info.height and info.height > 0) and info.height or 62
        local y, bottom = MIDDLE_INSET, height - MIDDLE_INSET
        while bottom - y > 0.01 do
            used = used + 1
            local tile = tiles[used]
            if not tile then
                tile = card:CreateTexture(nil, "BACKGROUND", nil, -1)
                tiles[used] = tile
            end
            SM.ForeverWindow.SetAtlas(tile, atlas)
            local h = math.min(tileH, bottom - y)
            if h < tileH then
                -- Cut from the art the game picked (normal or high-res).
                local left, top, _, tileBottom, right = tile:GetTexCoord()
                if left and tileBottom then
                    tile:SetTexCoord(left, right, top, top + (tileBottom - top) * h / tileH)
                end
            end
            tile:ClearAllPoints()
            tile:SetPoint("TOPLEFT", card, "TOPLEFT", 0, -y)
            tile:SetPoint("TOPRIGHT", card, "TOPRIGHT", 0, -y)
            tile:SetHeight(h)
            tile:Show()
            y = y + tileH
        end
    end
    for i = used + 1, #tiles do tiles[i]:Hide() end
    card.middleAtlas = atlas
end

function SM.CreateLegacyQuestCard(parent)
    local SetAtlas = SM.ForeverWindow.SetAtlas
    local template, opensMap = MapButtonTemplate(nil)
    local card = CreateFrame("Button", nil, parent, template)
    if opensMap then SetUpMapButton(card) end
    card:EnableMouse(true)
    card:SetSize(SM.LegacyQuestCardWidth, SM.LegacyQuestCardHeight)
    card.isLegacyCard = true
    card.rows = {}
    legacyCards[#legacyCards + 1] = card

    -- Closed: one card piece. Open: a top, a bottom and a middle that tiles
    -- down between them, so the card grows without stretching.
    card.bg = card:CreateTexture(nil, "BACKGROUND")
    card.bg:SetAllPoints()
    card.middleTiles = {}
    card.top = card:CreateTexture(nil, "BACKGROUND")
    card.top:SetPoint("TOPLEFT")
    card.top:SetPoint("TOPRIGHT")
    card.bottom = card:CreateTexture(nil, "BACKGROUND")
    card.bottom:SetPoint("BOTTOMLEFT")
    card.bottom:SetPoint("BOTTOMRIGHT")

    card.selected = CreateOutline(card, "BORDER", 1)
    SetOutlineShown(card.selected, false)
    -- A brighter copy of the outline that flashes on a card a search found.
    card.flash = CreateFrame("Frame", nil, card)
    card.flash:SetAllPoints()
    card.flash:SetFrameLevel(card:GetFrameLevel() + 2)
    CreateOutline(card.flash, "OVERLAY", 1)
    card.flash:Hide()
    local flash = card.flash:CreateAnimationGroup()
    for i = 1, 3 do
        local fadeIn = flash:CreateAnimation("Alpha")
        fadeIn:SetFromAlpha(0)
        fadeIn:SetToAlpha(1)
        fadeIn:SetDuration(0.25)
        fadeIn:SetOrder(i * 2 - 1)
        local fadeOut = flash:CreateAnimation("Alpha")
        fadeOut:SetFromAlpha(1)
        fadeOut:SetToAlpha(0)
        fadeOut:SetDuration(0.35)
        fadeOut:SetOrder(i * 2)
    end
    flash:SetScript("OnFinished", function() card.flash:Hide() end)
    card.flash.anim = flash
    CreateOutline(card, "HIGHLIGHT", 0.35)

    card.ribbon = card:CreateTexture(nil, "ARTWORK")
    card.ribbon:SetPoint("TOPLEFT", card, "TOPLEFT", 5, -4)
    card.ribbon:SetPoint("TOPRIGHT", card, "TOPRIGHT", -80, -4)
    card.ribbon:SetHeight(46)

    -- Quest giver portrait in the Legacy icon frame (LegacyChallengeIconFrameTemplate).
    local iconHolder = CreateFrame("Frame", nil, card)
    iconHolder:SetSize(60, 60)
    iconHolder:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -18)
    card.portrait = iconHolder:CreateTexture(nil, "ARTWORK")
    card.portrait:SetSize(50, 50)
    card.portrait:SetPoint("CENTER")
    local mask = iconHolder:CreateMaskTexture()
    mask:SetAllPoints(card.portrait)
    if SetAtlas(mask, LEGACY.iconMask) then card.portrait:AddMaskTexture(mask) end
    local iconFrame = iconHolder:CreateTexture(nil, "OVERLAY")
    SetAtlas(iconFrame, LEGACY.iconFrame, true)
    iconFrame:SetPoint("CENTER")

    card.title = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    card.title:SetPoint("TOPLEFT", card.ribbon, "TOPLEFT", 70, -18)
    card.title:SetPoint("RIGHT", card, "RIGHT", -80, 0)
    card.title:SetJustifyH("LEFT")
    card.title:SetWordWrap(false)

    -- Open or closed, as on the Legacy card.
    card.plusMinus = card:CreateTexture(nil, "OVERLAY")
    card.plusMinus:SetSize(20, 20)
    card.plusMinus:SetPoint("TOPLEFT", card, "TOPLEFT", 76, -49)

    -- The description: the quest's objective, or who gives it and where.
    card.npcLabel = card:CreateFontString(nil, "OVERLAY", "SystemFont_Shadow_Med1")
    card.npcLabel:SetJustifyH("LEFT")
    card.npcLabel:SetJustifyV("TOP")

    -- Top-right corner, where Legacy shows the date a challenge was done.
    card.statusBackground = card:CreateTexture(nil, "OVERLAY")
    SetAtlas(card.statusBackground, LEGACY.statusBackground, true)
    card.statusBackground:SetPoint("TOPRIGHT", card, "TOPRIGHT", -6, -3)
    local artWidth = card.statusBackground:GetWidth()
    card.statusBackgroundWidth = (artWidth and artWidth > 0) and artWidth or 124   -- the art's own width
    -- When it widens for a long dungeon name, its rounded ends keep their shape.
    if card.statusBackground.SetTextureSliceMargins then
        pcall(card.statusBackground.SetTextureSliceMargins, card.statusBackground, 10, 4, 10, 4)
    end
    card.check = card:CreateTexture(nil, "OVERLAY", nil, 1)
    SetAtlas(card.check, LEGACY.check, true)
    card.check:SetScale(0.5)
    card.check:SetPoint("TOPRIGHT", card, "TOPRIGHT", -20, -8)  -- in the check's half scale
    card.status = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    card.status:SetJustifyH("RIGHT")
    -- The quest log's dungeon or raid icon, before an instance quest's tag
    -- or, once it's done, its date.
    card.instanceIcon = card:CreateTexture(nil, "OVERLAY", nil, 1)
    card.instanceIcon:SetSize(16, 16)
    card.instanceIcon:SetPoint("RIGHT", card.status, "LEFT", -3, 0)
    card.instanceIcon:Hide()

    -- The open card's last line: who gives the quest (or what it needs
    -- first), and a button to track it.
    card.footer = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    card.footer:SetJustifyH("LEFT")
    card.footer:SetWordWrap(false)
    -- The same red button as Add New Friend and the start page's choice.
    local trackTemplate, trackOpensMap = MapButtonTemplate(nil)
    card.trackButton = SM.ForeverWindow.CreateRedButton
        and SM.ForeverWindow.CreateRedButton(card, 120, trackTemplate)
        or CreateFrame("Button", nil, card, MapButtonTemplate("UIPanelButtonTemplate"))
    if trackOpensMap then SetUpMapButton(card.trackButton) end
    card.trackButton:SetText(TRACK_QUEST or "Track Quest")
    local trackLabel = card.trackButton:GetFontString()
    card.trackButton:SetSize(math.max(120, (trackLabel and trackLabel:GetStringWidth() or 0) + 40), CARD.footerHeight)
    SetClickScript(card.trackButton, function(self)
        local owner = self:GetParent()
        SM.RunTrackButton(owner.storyData, owner.questEntry, self)
    end)
    card.footer:Hide()
    card.trackButton:Hide()

    -- Kept so shared code that touches card.icon still works.
    card.icon = card:CreateTexture(nil, "OVERLAY")
    card.icon:Hide()

    -- state: "done", "active" (in the quest log), "next", "optional",
    -- "locked" (has a requirement) or "later".
    function card:SetLegacyState(state, data, chapter, quest)
        local done = state == "done"
        -- Explorer mode: a quest counts as discovered once it's done, in the
        -- log or passed, or it's the one the story sends the player to next.
        -- Passing an optional quest doesn't count: the player never saw it.
        -- Until then its card keeps its place, nothing else; the
        -- next quest names its giver but not what they'll ask.
        local explorer = SM.IsExplorerMode and SM.IsExplorerMode()
        local passed = state == "passed" and not (quest and quest.optional)
        local undiscovered = explorer and not (done or state == "active" or passed or state == "next")
        local offerOnly = explorer and state == "next"
        self.undiscovered, self.offerOnly = undiscovered, offerOnly
        local objectives = (undiscovered or offerOnly) and {} or GetCardObjectives(self, done)
        -- An item step (quest.item) has no quest text of its own: the story's
        -- data writes its objective.
        local objectiveText = not (undiscovered or offerOnly) and SM.GetQuestCardObjectiveText(quest) or nil
        local giverText = undiscovered and L["Quest Undiscovered Text"] or GetQuestGiverText(data, quest)
        -- A quest that needs a reputation the player doesn't have yet says so
        -- under its objective, so the closed card shows it too.
        local repText = not (done or undiscovered or state == "active" or state == "passed")
            and SM.GetUnmetReputationText(quest) or nil
        local cardText = objectiveText or giverText
        if repText then cardText = cardText .. "\n|cffffd200" .. repText .. "|r" end
        -- A card opens when its closed face can't show everything: several
        -- objectives, or text cut short at the closed card's lines (measured
        -- at the open card's narrower width), which the open card shows whole.
        self.npcLabel:SetWidth(CARD.descriptionRight - CARD.descriptionXOpenable)
        self.npcLabel:SetMaxLines(CARD.collapsedLines)
        self.npcLabel:SetText(cardText)
        local cutShort = self.npcLabel.IsTruncated and self.npcLabel:IsTruncated() or false
        local expandable = #objectives > 1 or cutShort
        local expanded = expandable and quest ~= nil and quest == expandedQuest
        -- Legacy has two looks, finished and not. A quest in the log keeps
        -- the unfinished art but is in full colour, so it doesn't read as not
        -- started yet.
        local dimmed = not done and not expanded and state ~= "active"
        self.expandable = expandable
        self.expanded = expanded
        if expanded then
            expandedCard = self
            EnsureCardEvents()
        end

        SetAtlas(self.bg, done and LEGACY.card or LEGACY.cardDim)
        SetAtlas(self.top, done and LEGACY.top or LEGACY.topDim, true)
        SetAtlas(self.bottom, done and LEGACY.bottom or LEGACY.bottomDim, true)
        self.bg:SetShown(not expanded)
        self.top:SetShown(expanded)
        self.bottom:SetShown(expanded)
        SetAtlas(self.ribbon, done and LEGACY.ribbon or LEGACY.ribbonDim)
        local highlighted = quest ~= nil and quest == highlightedQuest
        SetOutlineShown(self.selected, expanded or highlighted)
        if highlighted and highlightPending then
            highlightPending = false
            self.flash:Show()
            self.flash.anim:Stop()
            self.flash.anim:Play()
            ScrollCardIntoView(self)
        elseif not highlighted and self.flash:IsShown() then
            self.flash.anim:Stop()
            self.flash:Hide()
        end
        SetAtlas(self.plusMinus, expanded and LEGACY.minus or LEGACY.plus)
        self.plusMinus:SetShown(expandable)

        local displayID = quest and SM.GetQuestGiverDisplayID(data, quest.npc)
        local iconPath = data and ((data.chapterIcons and chapter and data.chapterIcons[chapter.chapter]) or data.icon)
        -- An item step with no giver to picture (q.item, no npc) shows its item,
        -- and so does a quest an item starts (q.startItem: the Forlorn Necklace).
        -- A quest about an item in the player's bags can show it instead of its
        -- giver (q.cardItem: Rexxar's Testament).
        local shownItem = quest and (quest.cardItem or (not displayID and (quest.item or quest.startItem)))
        local itemIcon = shownItem and GetItemIconByID and GetItemIconByID(shownItem)
        if undiscovered then
            self.portrait:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            self.portrait:SetTexture(UNDISCOVERED_ICON)
            self.title:SetText(L["Quest Undiscovered Title"])
            self.tooltipTitle, self.tooltipNPC = L["Quest Undiscovered Title"], nil
            self.tooltipStatus, self.tooltipRequirement = nil, nil
        elseif itemIcon then
            self.portrait:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            self.portrait:SetTexture(itemIcon)
        else
            SM.SetChapterPortrait(self.portrait, displayID, iconPath, quest and quest.id)
        end
        self.portrait:SetDesaturated(dimmed)

        local descriptionX = expandable and CARD.descriptionXOpenable or CARD.descriptionX
        self.npcLabel:ClearAllPoints()
        self.npcLabel:SetPoint("TOPLEFT", self, "TOPLEFT", descriptionX, -CARD.descriptionTop)
        self.npcLabel:SetWidth(CARD.descriptionRight - descriptionX)
        self.npcLabel:SetMaxLines(expanded and 0 or CARD.collapsedLines)
        self.npcLabel:SetText(cardText)

        -- Done: the day it was turned in and a check, as Legacy dates a
        -- finished challenge (just the check if the day isn't known).
        -- An unfinished dungeon or raid quest says so in the corner instead.
        -- Either way a dungeon or raid quest keeps the quest log's icon there.
        local turnedIn = done and SM.GetQuestTurnInDate and SM.GetQuestTurnInDate(quest)
        local instanceTag, instanceIcon
        if not undiscovered then instanceTag, instanceIcon = GetInstanceQuestTag(quest) end
        local instanceName = instanceTag and GetInstanceName(quest)
        self.tooltipInstance = instanceName
            and ((CreateAtlasMarkup and instanceIcon) and (CreateAtlasMarkup(instanceIcon, 14, 14) .. " ") or "") .. instanceName
            or nil
        -- WoW keeps no completion dates, so quests finished before Story
        -- Mode started saving them say Completed instead.
        local statusText = (turnedIn and FormatTurnInDate(turnedIn))
            or (done and L["Quest Status Completed"]) or instanceTag
            or (state == "active" and L["Quest Status In Progress"])
            or (state == "optional" and not undiscovered and L["Quest Status Optional"]) or nil
        self.status:SetText(statusText or "")
        self.status:ClearAllPoints()
        if done then
            self.status:SetPoint("RIGHT", self.check, "LEFT", 0, 0)
        else
            self.status:SetPoint("RIGHT", self.statusBackground, "RIGHT", -8, 0)
        end
        self.status:SetTextColor(1, 0.82, 0)
        self.statusBackground:SetShown(done or statusText ~= nil)
        self.check:SetShown(done)
        local showIcon = instanceIcon ~= nil and (done or statusText == instanceTag)
        if showIcon then self.instanceIcon:SetAtlas(instanceIcon) end
        self.instanceIcon:SetShown(showIcon)
        -- A dungeon's name can be longer than the corner's art: the art widens
        -- to hold it (the check or right edge, the text, the icon, a margin).
        local needed = (self.status:GetStringWidth() or 0) + (done and 30 or 8) + (showIcon and 19 or 0) + 14
        self.statusBackground:SetWidth(math.max(self.statusBackgroundWidth, needed))

        local color = dimmed and GRAY or WHITE
        self.title:SetTextColor(color[1], color[2], color[3])
        self.npcLabel:SetTextColor(color[1], color[2], color[3])

        local height = SM.LegacyQuestCardHeight
        local y = CARD.descriptionTop + math.ceil(self.npcLabel:GetStringHeight() or 0)
        local objectivesHeight = LayoutObjectives(self, expanded and objectives or {}, y + CARD.objectivesGap)
        if objectivesHeight > 0 then y = y + CARD.objectivesGap + objectivesHeight end

        local requirement = self.tooltipRequirement
        -- A reputation the card already shows isn't said twice.
        local footerText = (requirement ~= repText and requirement)
            or (objectiveText and giverText ~= "" and giverText) or nil
        local canTrack = expanded and not done and not requirement
        self.footer:SetShown(expanded and footerText ~= nil)
        self.trackButton:SetShown(canTrack)
        if expanded then
            local footerY = -(y + CARD.footerGap)
            self.trackButton:ClearAllPoints()
            self.trackButton:SetPoint("TOPRIGHT", self, "TOPRIGHT", -CARD.rowInset, footerY)
            self.footer:ClearAllPoints()
            self.footer:SetPoint("LEFT", self, "TOPLEFT", CARD.rowInset + 6, footerY - CARD.footerHeight / 2)
            self.footer:SetWidth(SM.LegacyQuestCardWidth - 2 * CARD.rowInset - 6
                - (canTrack and self.trackButton:GetWidth() + 12 or 0))
            self.footer:SetText(footerText or "")
            local footerColor = requirement and REQUIREMENT or C_GOLD
            self.footer:SetTextColor(footerColor[1], footerColor[2], footerColor[3])
            if footerText or canTrack then y = y + CARD.footerGap + CARD.footerHeight end
            height = math.max(height, y + CARD.bottom)
        end
        self:SetHeight(height)
        LayoutMiddle(self, expanded and (done and LEGACY.middle or LEGACY.middleDim) or nil, height)
    end

    return card
end

-- The Legacy points a challenge gives, as the Legacy window reads them
-- (AchievementFrame_GetOverridePoints), or nil.
local function GetLegacyPoints(achievementID)
    local consts = Constants and Constants.LegacyConsts
    local currencyID = consts and consts.LEGACY_POINTS_TRAIT_CURRENCY_ID
    if not (currencyID and C_Traits and C_Traits.GetTraitCurrencyForAchievement) then return nil end
    local ok, points = pcall(C_Traits.GetTraitCurrencyForAchievement, currencyID, achievementID)
    return ok and type(points) == "number" and points or nil
end

-- WoW Forever: a Legacy challenge a chapter's chain earns, on the card the
-- Legacy window shows it on: its icon, name and description, its points on
-- the shield, and once this character has earned it, the day and a check.
-- Clicking it opens the Legacy window at the challenge.
function SM.CreateLegacyChallengeCard(parent)
    local SetAtlas = SM.ForeverWindow.SetAtlas
    local card = SM.CreateLegacyQuestCard(parent)
    card.shield = card:CreateTexture(nil, "ARTWORK")
    SetAtlas(card.shield, LEGACY.shield)
    card.shield:SetSize(35, 51)
    card.shield:SetPoint("TOPRIGHT", card, "TOPRIGHT", -14, -26)
    card.points = card:CreateFontString(nil, "OVERLAY", "GameFontNormalMed3")
    card.points:SetPoint("CENTER", card.shield, "CENTER", -1, -4)
    -- Hovering the shield says what the challenge gives ("Earn 1 Legacy
    -- Point."), as on the Legacy card: the same 64 x 64 corner (the shield's
    -- Button in LegacyChallengeTemplate) and the game's own tooltip beside it
    -- (AchievementShield_OnEnter). A click on it still goes to the card.
    card.shieldHover = CreateFrame("Frame", nil, card)
    card.shieldHover:SetSize(64, 64)
    card.shieldHover:SetPoint("TOPRIGHT", card, "TOPRIGHT", -6, -2)
    card.shieldHover:SetFrameLevel(card:GetFrameLevel() + 3)
    if card.shieldHover.SetMouseClickEnabled then
        card.shieldHover:SetMouseMotionEnabled(true)
        card.shieldHover:SetMouseClickEnabled(false)
    else
        card.shieldHover:EnableMouse(true)
    end
    card.shieldHover:SetScript("OnEnter", function(self)
        local rewardText = card.challengeID and select(11, GetAchievementInfo(card.challengeID))
        if not GameTooltip or type(rewardText) ~= "string" or rewardText == "" then return end
        SMTooltip:Hide()
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(rewardText)
        GameTooltip:Show()
    end)
    card.shieldHover:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)

    function card:SetLegacyChallenge(achievementID)
        local _, name, _, completed, month, day, year, description, flags, icon, _, _, wasEarnedByMe =
            GetAchievementInfo(achievementID)
        -- As in the Legacy window, one earned by another character still
        -- looks unfinished here.
        local earned = completed and wasEarnedByMe
        -- An account-wide challenge has Legacy's blue ribbon, any other the brown.
        local accountFlag = ACHIEVEMENT_FLAGS_ACCOUNT or 0x20000
        local accountWide = type(flags) == "number" and bit and bit.band(flags, accountFlag) == accountFlag
        self.challengeID, self.challengeName = achievementID, name

        SetAtlas(self.bg, earned and LEGACY.card or LEGACY.cardDim)
        self.bg:Show()
        self.top:Hide()
        self.bottom:Hide()
        LayoutMiddle(self, nil, SM.LegacyQuestCardHeight)
        if accountWide then
            SetAtlas(self.ribbon, earned and LEGACY.ribbonAccount or LEGACY.ribbonAccountDim)
        else
            SetAtlas(self.ribbon, earned and LEGACY.ribbon or LEGACY.ribbonDim)
        end
        SetOutlineShown(self.selected, false)
        self.plusMinus:Hide()
        self.footer:Hide()
        self.trackButton:Hide()
        self.instanceIcon:Hide()

        self.portrait:SetTexture(icon or UNDISCOVERED_ICON)
        self.portrait:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        self.portrait:SetDesaturated(not earned)
        self.title:SetText(name or "")
        self.npcLabel:ClearAllPoints()
        self.npcLabel:SetPoint("TOPLEFT", self, "TOPLEFT", CARD.descriptionX, -CARD.descriptionTop)
        self.npcLabel:SetWidth(CARD.challengeDescriptionWidth)
        self.npcLabel:SetMaxLines(CARD.collapsedLines)
        self.npcLabel:SetText(description or "")
        local color = earned and WHITE or GRAY
        self.title:SetTextColor(color[1], color[2], color[3])
        self.npcLabel:SetTextColor(color[1], color[2], color[3])

        -- Legacy has no shield for a challenge worth no points.
        local points = GetLegacyPoints(achievementID)
        self.points:SetText(points and points > 0 and tostring(points) or "")
        local hasPoints = points ~= nil and points > 0
        self.shield:SetShown(hasPoints)
        self.points:SetShown(hasPoints)
        self.shieldHover:SetShown(hasPoints)

        local dateText = earned and month and month > 0 and FormatShortDate and FormatShortDate(day, month, year) or ""
        self.status:SetText(dateText)
        self.status:ClearAllPoints()
        self.status:SetPoint("RIGHT", self.check, "LEFT", 0, 0)
        self.status:SetTextColor(1, 0.82, 0)
        self.statusBackground:SetShown(earned)
        self.check:SetShown(earned)
        self:SetHeight(SM.LegacyQuestCardHeight)
    end

    card:SetScript("OnEnter", function(self)
        if not (self.challengeID and LEGACY_CHALLENGE_FRAME_TITLE) then return end
        SMTooltip:SetOwner(self, "ANCHOR_RIGHT")
        SMTooltip:ClearLines()
        SMTooltip:AddLine(self.challengeName or "", 1, 1, 1)
        SMTooltip:AddLine(string.format(L["Legacy Challenge Open Format"], LEGACY_CHALLENGE_FRAME_TITLE), 0.5, 0.5, 0.5)
        SMTooltip:Show()
    end)
    card:SetScript("OnLeave", function() SMTooltip:Hide() end)
    card:SetScript("OnClick", function(self)
        if not self.challengeID then return end
        -- Shift-click links it in chat, as Legacy does.
        if IsShiftKeyDown() and GetAchievementLink and ChatEdit_InsertLink
            and ChatEdit_InsertLink(GetAchievementLink(self.challengeID)) then
            return
        end
        SMTooltip:Hide()
        -- The Legacy window opens where ours sits.
        local storyFrame = SM.GetStoryModeFrame and SM.GetStoryModeFrame()
        if storyFrame then storyFrame:Hide() end
        SM.OpenLegacyChallenge(self.challengeID)
    end)
    return card
end
