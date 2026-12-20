local _, SM = ...
local L = SM.L

-- The Progress tab's chapter track: a portrait node per chapter on a strip
-- that slides to keep the selected chapter in the middle, with arrows and the
-- mouse wheel to step through it, and under it the selected chapter: its
-- title, summary and note, the Mark as Viewed button, its achievement and its
-- quest cards. StoryMode.lua makes the frames once (SM.CreateChapterTrack)
-- and hands them on through SM.DetailUI; ProgressTab.lua puts the open
-- story's chapters on the track.

local C_BODY = SM.UIColors.body
local C_GOLD = SM.UIColors.gold
local C_DIM = SM.UIColors.dim
local SOLID = SM.SOLID_TEXTURE
local SMTooltip  -- SM.Tooltip, read when the track is made

-- Node ring colors, for ProgressTab.lua's track builder and for
-- UpdateTrackNodes, which restores each node's color when the selection
-- moves.
local RING_GREEN_R, RING_GREEN_G, RING_GREEN_B = 0.35, 0.78, 0.28
local RING_GOLD_R,  RING_GOLD_G,  RING_GOLD_B  = 1.0,  0.82, 0.35

-- ══ Renown-Track Style Chapter Selector + Quest Cards ══════════════════
-- Horizontal chapter track with quest detail cards below

local TRACK_NODE_SIZE = 48      -- portrait circle diameter
-- Space between nodes (contains arrow); wider for Legacy's arrow. Set when
-- the track is made: the Forever window can still fail and fall back to the
-- usual one while StoryMode.lua loads.
local TRACK_ARROW_GAP
local TRACK_STEP                -- TRACK_NODE_SIZE + TRACK_ARROW_GAP
local TRACK_H = 72              -- track container height
SM.TrackArrowSize = (SM.IsMainlineClient()) and 14 or 18

local QCARD_GAP = 3            -- gap between cards

local NAV_ARROW_SIZE = 26
local NAV_ARROW_INSET = 12

-- State
local dSelectedChapter = 1
local dTrackChapterCount = 0
function SM.SetProgressSelectedChapter(index)
    dSelectedChapter = index or 1
end
function SM.GetProgressSelectedChapter()
    return dSelectedChapter
end
function SM.SetProgressChapterCount(count)
    dTrackChapterCount = count or 0
end

-- The frames, made by SM.CreateChapterTrack.
local detailChild, CP
local dProgSummary
local dTrackContainer, dTrackClip, dTrackInner
local dTrackLeftBtn, dTrackLeftTex, dTrackRightBtn, dTrackRightTex
local dChapterTitle, dChapterSummary, dChapterNote, dMarkViewedBtn, dChapterAchievement
-- Full-size achievement card for chapters that have no quest list.
local dChapterAchievementCard
-- WoW Forever: the Legacy challenge cards after a chapter's quests (LegacyQuestCard.lua), made when first needed.
local dLegacyChallengeCards = {}
local dTrackNodes = {}
local dTrackArrows = {}
local dQuestCards = {}

local LayoutSelectedChapter  -- defined below; the arrows and the mouse wheel call it

-- Centers the track so selected chapter is in the middle of the clip
-- Also applies distance-based alpha fade to each node
function SM.CenterTrackOnSelected(clipW)
    if clipW <= 0 then clipW = 350 end
    local selCenterX = (dSelectedChapter - 1) * TRACK_STEP + TRACK_NODE_SIZE / 2
    local offset = selCenterX - clipW / 2
    dTrackInner:ClearAllPoints()
    dTrackInner:SetPoint("LEFT", dTrackClip, "LEFT", -offset, 0)
    -- Apply distance-based alpha fade to nodes
    local center = clipW / 2
    local fadeStart = center - TRACK_NODE_SIZE  -- start fading past this distance
    local fadeEnd = clipW / 2 + 10             -- fully faded at edge
    for i, node in ipairs(dTrackNodes) do
        if not node:IsShown() then break end
        local nodeCenter = (i - 1) * TRACK_STEP + TRACK_NODE_SIZE / 2 - offset
        local dist = math.abs(nodeCenter - center)
        if dist <= fadeStart then
            node:SetAlpha(1.0)
        elseif dist >= fadeEnd then
            node:SetAlpha(0.0)
        else
            node:SetAlpha(1.0 - (dist - fadeStart) / (fadeEnd - fadeStart))
        end
    end
    -- Same for between-node arrows
    for i, arrow in ipairs(dTrackArrows) do
        if not arrow:IsShown() then break end
        local arrowX = (i - 1) * TRACK_STEP + TRACK_NODE_SIZE + TRACK_ARROW_GAP / 2 - offset
        local dist = math.abs(arrowX - center)
        if dist <= fadeStart then
            arrow:SetAlpha(1.0)
        elseif dist >= fadeEnd then
            arrow:SetAlpha(0.0)
        else
            arrow:SetAlpha(1.0 - (dist - fadeStart) / (fadeEnd - fadeStart))
        end
    end
end

-- ── Track node pool ─────────────────────────────────────────────────
function SM.CreateTrackNode(parent)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(TRACK_NODE_SIZE, TRACK_NODE_SIZE)

    -- Portrait
    local portrait = btn:CreateTexture(nil, "ARTWORK")
    portrait:SetSize(TRACK_NODE_SIZE - 4, TRACK_NODE_SIZE - 4)
    portrait:SetPoint("TOP", btn, "TOP", 0, 0)
    portrait:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    portrait:SetTexelSnappingBias(0)
    portrait:SetSnapToPixelGrid(false)

    local mask = btn:CreateMaskTexture()
    mask:SetTexture("Interface/CHARACTERFRAME/TempPortraitAlphaMask",
        "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(portrait)
    portrait:AddMaskTexture(mask)
    btn.portrait = portrait
    btn.portraitMask = mask

    -- Ring (circle border, shown for normal chapters)
    local ring = btn:CreateTexture(nil, "OVERLAY")
    local hasRingAtlas = SM.SafeSetAtlas(ring, "ui-frame-genericplayerchoice-portrait-border", false)
    if not hasRingAtlas then
        hasRingAtlas = SM.SafeSetTexture(ring, SM.ClassicPortraitRing)
            or SM.SafeSetTexture(ring, SM.ClassicPortraitRingFallback)
            or SM.SafeSetTexture(ring, "Interface\\Buttons\\UI-ActionButton-Border")
    end
    if hasRingAtlas then
        if SM.IsMainlineClient() then
            ring:SetPoint("TOPLEFT", portrait, "TOPLEFT", -3, 3)
            ring:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", 3, -3)
        else
            ring:SetPoint("CENTER", portrait, "CENTER", 0, 0)
            ring:SetSize(TRACK_NODE_SIZE + 64, TRACK_NODE_SIZE + 64)
            ring:SetBlendMode("ADD")
            ring:SetVertexColor(1, 1, 1)
        end
    else
        ring:Hide()
    end
    btn.ring = ring
    btn.hasRingAtlas = hasRingAtlas

    local portraitBorder = SM.CreateSimpleBorder(btn, 2, "OVERLAY")
    portraitBorder.top:ClearAllPoints()
    portraitBorder.top:SetPoint("TOPLEFT", portrait, "TOPLEFT", -2, 2)
    portraitBorder.top:SetPoint("TOPRIGHT", portrait, "TOPRIGHT", 2, 2)
    portraitBorder.bottom:ClearAllPoints()
    portraitBorder.bottom:SetPoint("BOTTOMLEFT", portrait, "BOTTOMLEFT", -2, -2)
    portraitBorder.bottom:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", 2, -2)
    portraitBorder.left:ClearAllPoints()
    portraitBorder.left:SetPoint("TOPLEFT", portrait, "TOPLEFT", -2, 2)
    portraitBorder.left:SetPoint("BOTTOMLEFT", portrait, "BOTTOMLEFT", -2, -2)
    portraitBorder.right:ClearAllPoints()
    portraitBorder.right:SetPoint("TOPRIGHT", portrait, "TOPRIGHT", 2, 2)
    portraitBorder.right:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", 2, -2)
    SM.SetSimpleBorder(portraitBorder, 0.55, 0.48, 0.38, hasRingAtlas and 0 or 0.65)
    btn.portraitBorder = portraitBorder

    -- Square border (shown instead of ring for gated/prerequisite chapters).
    -- OVERLAY sublevel 5 places it above hl (sublevel -1) and ring (sublevel 0)
    -- within the same frame, so sublevel ordering is always guaranteed.
    local squareBorder = btn:CreateTexture(nil, "OVERLAY", nil, 5)
    if not SM.SafeSetAtlas(squareBorder, "talents-node-square-gray", false) then
        squareBorder:Hide()
    end
    squareBorder:SetPoint("TOPLEFT", portrait, "TOPLEFT", -3, 3)
    squareBorder:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", 3, -3)
    squareBorder:Hide()
    btn.squareBorder = squareBorder

    -- Checkmark badge (top-right), sublevel 6 so it sits above squareBorder
    local checkmark = btn:CreateTexture(nil, "OVERLAY", nil, 6)
    if not SM.SafeSetAtlas(checkmark, "common-icon-checkmark", false) then
        SM.SafeSetTexture(checkmark, "Interface\\Buttons\\UI-CheckBox-Check")
    end
    checkmark:SetSize(18, 18)
    checkmark:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", 5, -5)
    checkmark:Hide()
    btn.checkmark = checkmark

    -- Active glow (same as hover but always-on for selected node)
    local activeGlow = btn:CreateTexture(nil, "ARTWORK", nil, 3)
    activeGlow:SetTexture("Interface/Buttons/WHITE8x8")
    activeGlow:SetAllPoints(portrait)
    activeGlow:SetVertexColor(1, 0.82, 0.50, 0.25)
    local glowMask = btn:CreateMaskTexture()
    glowMask:SetTexture("Interface/CHARACTERFRAME/TempPortraitAlphaMask",
        "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    glowMask:SetAllPoints(portrait)
    activeGlow:AddMaskTexture(glowMask)
    activeGlow:Hide()
    btn.activeGlow = activeGlow
    btn.glowMask = glowMask

    -- Hover glow mirrors the selected-node treatment without altering selection.
    local hoverGlow = btn:CreateTexture(nil, "ARTWORK", nil, 4)
    hoverGlow:SetTexture("Interface/Buttons/WHITE8x8")
    hoverGlow:SetAllPoints(portrait)
    hoverGlow:SetVertexColor(1, 0.82, 0.50, 0.25)
    local hoverGlowMask = btn:CreateMaskTexture()
    hoverGlowMask:SetTexture("Interface/CHARACTERFRAME/TempPortraitAlphaMask",
        "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    hoverGlowMask:SetAllPoints(portrait)
    hoverGlow:AddMaskTexture(hoverGlowMask)
    hoverGlow:Hide()
    btn.hoverGlow = hoverGlow
    btn.hoverGlowMask = hoverGlowMask

    -- Down-arrow indicator (below node, points to quest cards)
    local downArrow = btn:CreateTexture(nil, "OVERLAY", nil, 3)
    SM.SetStoryArrowTexture(downArrow, "down", false)
    local downArrowSize = (SM.IsMainlineClient()) and 16 or 22
    local downArrowOffsetY = (SM.IsMainlineClient()) and 3 or 6
    downArrow:SetSize(downArrowSize, downArrowSize)
    downArrow:SetPoint("TOP", portrait, "BOTTOM", 0, downArrowOffsetY)
    downArrow:SetVertexColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
    downArrow:Hide()
    btn.downArrow = downArrow

    -- Tooltip
    btn:SetScript("OnEnter", function(self)
        self.hoverGlow:SetVertexColor(1, 0.82, 0.50, self.isDimmed and 0.36 or 0.25)
        self.hoverGlow:Show()
        if self.isGated then
            self.squareBorder:SetVertexColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
            self.squareBorder:SetAlpha(1.0)
            SM.SetSimpleBorder(self.portraitBorder, C_GOLD[1], C_GOLD[2], C_GOLD[3], self.hasRingAtlas and 0 or 1.0)
        else
            self.ring:SetVertexColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
            self.ring:SetAlpha(1.0)
            SM.SetSimpleBorder(self.portraitBorder, C_GOLD[1], C_GOLD[2], C_GOLD[3], self.hasRingAtlas and 0 or 1.0)
        end
        if self.tooltipTitle then
            SMTooltip:SetOwner(self, "ANCHOR_RIGHT")
            SMTooltip:ClearLines()
            SMTooltip:AddLine(self.tooltipTitle, 1, 1, 1)
            if self.tooltipBody then
                SMTooltip:AddLine(self.tooltipBody, C_BODY[1], C_BODY[2], C_BODY[3], true)
            end
            if self.tooltipProgress then
                SMTooltip:AddLine(" ")
                SMTooltip:AddLine(self.tooltipProgress, C_DIM[1], C_DIM[2], C_DIM[3])
            end
            if self.tooltipAchievementID then
                local _, achName, _, achDone = GetAchievementInfo(self.tooltipAchievementID)
                if achName then
                    SMTooltip:AddLine(" ")
                    if achDone then
                        SMTooltip:AddLine(achName, 0.45, 0.90, 0.35)
                    else
                        SMTooltip:AddLine(achName, C_GOLD[1], C_GOLD[2], C_GOLD[3])
                    end
                end
            end
            SMTooltip:Show()
        end
    end)
    btn:SetScript("OnLeave", function(self)
        self.hoverGlow:Hide()
        if self.borderA then
            if self.isGated then
                self.squareBorder:SetVertexColor(self.borderR, self.borderG, self.borderB)
                self.squareBorder:SetAlpha(self.borderA)
                SM.SetSimpleBorder(self.portraitBorder, self.borderR, self.borderG, self.borderB, self.hasRingAtlas and 0 or self.borderA)
            else
                self.ring:SetVertexColor(self.borderR, self.borderG, self.borderB)
                self.ring:SetAlpha(self.borderA)
                SM.SetSimpleBorder(self.portraitBorder, self.borderR, self.borderG, self.borderB, self.hasRingAtlas and 0 or self.borderA)
            end
        end
        SMTooltip:Hide()
    end)

    if SM.ForeverWindow then SM.ForeverWindow.DecorateChapterNode(btn) end
    return btn
end

-- ── Achievement row ──────────────────────────────────────────────────
local AROW_H     = 44    -- row height
local AROW_MAX_W = 300   -- max row width, centered in the panel
local AICON_SZ   = 32    -- icon size
local AROW_PAD   = 16    -- inner left/right padding

function SM.CreateAchievementRow(parent)
    local row = CreateFrame("Button", nil, parent)
    row:SetHeight(AROW_H)
    row:EnableMouse(true)

    -- Hover: fading gradient tint (transparent → tint → transparent), shown/hidden manually
    local hlL = row:CreateTexture(nil, "BACKGROUND")
    hlL:SetTexture(SOLID)
    hlL:SetPoint("LEFT",  row, "LEFT",   0, 0)
    hlL:SetPoint("RIGHT", row, "CENTER", 0, 0)
    hlL:SetHeight(AROW_H)
    hlL:SetGradient("HORIZONTAL",
        CreateColor(C_BODY[1], C_BODY[2], C_BODY[3], 0),
        CreateColor(C_BODY[1], C_BODY[2], C_BODY[3], 0.12))
    hlL:Hide()
    local hlR = row:CreateTexture(nil, "BACKGROUND")
    hlR:SetTexture(SOLID)
    hlR:SetPoint("LEFT",  row, "CENTER", 0, 0)
    hlR:SetPoint("RIGHT", row, "RIGHT",  0, 0)
    hlR:SetHeight(AROW_H)
    hlR:SetGradient("HORIZONTAL",
        CreateColor(C_BODY[1], C_BODY[2], C_BODY[3], 0.12),
        CreateColor(C_BODY[1], C_BODY[2], C_BODY[3], 0))
    hlR:Hide()
    row.hlL, row.hlR = hlL, hlR

    -- Icon
    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(AICON_SZ, AICON_SZ)
    icon:SetPoint("LEFT", row, "LEFT", AROW_PAD, 0)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.icon = icon

    -- Talent node square border, tinted gold
    local iconBorder = row:CreateTexture(nil, "OVERLAY", nil, 2)
    if not SM.SafeSetAtlas(iconBorder, "talents-node-square-gray", false) then
        iconBorder:Hide()
    end
    iconBorder:SetSize(AICON_SZ + 8, AICON_SZ + 8)
    iconBorder:SetPoint("CENTER", icon, "CENTER", 0, 0)
    iconBorder:SetVertexColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
    row.iconBorder = iconBorder

    -- Achievement name
    local title = SM.NoShadow(row:CreateFontString(nil, "ARTWORK", "GameFontNormal"))
    title:SetPoint("LEFT",  icon, "RIGHT",  10,        0)
    title:SetPoint("RIGHT", row,  "RIGHT",  -AROW_PAD, 0)
    title:SetJustifyH("LEFT")
    title:SetWordWrap(false)
    row.title = title

    -- Tooltip + hover
    row:SetScript("OnEnter", function(self)
        hlL:Show(); hlR:Show()
        if not self.achievementID then return end
        local _, achName, _, completed, month, day, year, description, _, _, _, rewardText =
            GetAchievementInfo(self.achievementID)
        SMTooltip:SetOwner(self, "ANCHOR_RIGHT")
        SMTooltip:ClearLines()
        SMTooltip:AddLine(achName or "", 1, 1, 1)
        -- Completion status
        if completed then
            local dateStr = (month and month > 0)
                and (" — " .. month .. "/" .. day .. "/" .. year) or ""
            SMTooltip:AddLine(L["Achievement Earned"] .. dateStr, 0.2, 0.83, 0.2)
        else
            SMTooltip:AddLine(L["Achievement Not Yet Earned"], C_DIM[1], C_DIM[2], C_DIM[3])
        end
        -- Description
        if description and description ~= "" then
            SMTooltip:AddLine(" ")
            SMTooltip:AddLine(description, C_BODY[1], C_BODY[2], C_BODY[3], true)
        end
        -- Criteria
        local numCriteria = GetAchievementNumCriteria(self.achievementID)
        if numCriteria and numCriteria > 0 then
            SMTooltip:AddLine(" ")
            SMTooltip:AddLine(L["Achievement Criteria"], C_GOLD[1], C_GOLD[2], C_GOLD[3])
            for i = 1, numCriteria do
                local criteriaName, _, critCompleted = GetAchievementCriteriaInfo(self.achievementID, i)
                if criteriaName and criteriaName ~= "" then
                    local check = critCompleted and "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t" or "|TInterface\\RaidFrame\\ReadyCheck-NotReady:12:12|t"
                    local r, g, b = critCompleted and 0.2 or C_BODY[1], critCompleted and 0.83 or C_BODY[2], critCompleted and 0.2 or C_BODY[3]
                    SMTooltip:AddLine(check .. " " .. criteriaName, r, g, b, true)
                end
            end
        end
        -- Reward
        if type(rewardText) == "string" and rewardText ~= "" then
            SMTooltip:AddLine(" ")
            SMTooltip:AddLine(string.format(L["Achievement Reward Format"], rewardText), C_GOLD[1], C_GOLD[2], C_GOLD[3], true)
        end
        SMTooltip:AddLine(" ")
        SMTooltip:AddLine(L["Achievement Open Log"], 0.5, 0.5, 0.5)
        SMTooltip:Show()
    end)
    row:SetScript("OnLeave", function()
        hlL:Hide(); hlR:Hide()
        SMTooltip:Hide()
    end)
    row:SetScript("OnClick", function(self)
        if not self.achievementID then return end
        SMTooltip:Hide()
        SM.GetStoryModeFrame():Hide()
        if not AchievementFrame then SM.LoadAddOn("Blizzard_AchievementUI") end
        if AchievementFrame and ShowUIPanel and AchievementFrame_SelectAchievement then
            ShowUIPanel(AchievementFrame)
            AchievementFrame_SelectAchievement(self.achievementID)
        end
    end)

    return row
end

-- ── The selected chapter ────────────────────────────────────────────
-- LayoutSelectedChapter (at the end) lays out the selected chapter a step at
-- a time: the track's arrows and nodes, the chapter's title, summary and
-- note, its Mark as Viewed button and achievement, its quest cards and Legacy
-- challenge cards, and last the page's height.

-- The arrows either side of the track, lit where there's a chapter to step to.
local function UpdateTrackArrows()
    local canGoLeft = dSelectedChapter > 1
    local canGoRight = dSelectedChapter < dTrackChapterCount
    dTrackLeftBtn:SetEnabled(canGoLeft)
    dTrackLeftTex:SetVertexColor(canGoLeft and 0.85 or 0.3, canGoLeft and 0.75 or 0.25, canGoLeft and 0.55 or 0.2)
    dTrackLeftTex:SetAlpha(canGoLeft and 1.0 or 0.3)
    dTrackRightBtn:SetEnabled(canGoRight)
    dTrackRightTex:SetVertexColor(canGoRight and 0.85 or 0.3, canGoRight and 0.75 or 0.25, canGoRight and 0.55 or 0.2)
    dTrackRightTex:SetAlpha(canGoRight and 1.0 or 0.3)
end

-- A node's ring in a colour (Classic's ring art keeps its own) and, for a
-- retail chapter with prerequisites, its square border instead.
local function SetNodeBorder(node, r, g, b, a)
    if SM.IsMainlineClient() then
        node.ring:SetVertexColor(r, g, b)
    else
        node.ring:SetVertexColor(1, 1, 1)
    end
    local ringAlpha = (SM.IsMainlineClient()) and a or 1.0
    node.ring:SetAlpha(ringAlpha)
    node.borderR, node.borderG, node.borderB, node.borderA = r, g, b, ringAlpha
    if node.isGated then
        node.squareBorder:SetVertexColor(r, g, b)
        node.squareBorder:SetAlpha(a)
    end
end

-- The nodes: the selected one gets the gold ring, its glow and the arrow
-- down to the chapter; the others get back the ring of how far along they
-- are. WoW Forever's Legacy nodes style themselves.
local function UpdateTrackNodes(data, chapters)
    for i, node in ipairs(dTrackNodes) do
        if not node:IsShown() then break end
        local thCh = chapters[i]
        local cd, ct = 0, 0
        local isComp, isAct = false, false
        if thCh then
            cd, ct = SM.GetChapterProgress(thCh)
            isComp = cd == ct and ct > 0
            isAct = cd > 0 and not isComp
            local qDone, qTotal = SM.GetChapterQuestCount(thCh)
            node.tooltipProgress = qDone .. " / " .. qTotal .. " quests"
        end

        if i == dSelectedChapter then
            SetNodeBorder(node, C_GOLD[1], C_GOLD[2], C_GOLD[3], 1.0)
            if isComp then
                node.checkmark:Show()
            else
                node.checkmark:Hide()
            end
            node.activeGlow:Show()
            node.downArrow:Show()
        else
            node.activeGlow:Hide()
            node.downArrow:Hide()
            if thCh then
                if thCh.loreOnly then
                    if isComp then
                        SetNodeBorder(node, RING_GREEN_R, RING_GREEN_G, RING_GREEN_B, 0.8)
                        node.checkmark:Show()
                    else
                        SetNodeBorder(node, 0.55, 0.48, 0.38, 0.55)
                        node.checkmark:Hide()
                    end
                else
                    if isComp then
                        SetNodeBorder(node, RING_GREEN_R, RING_GREEN_G, RING_GREEN_B, 0.8)
                    elseif isAct then
                        SetNodeBorder(node, RING_GOLD_R, RING_GOLD_G, RING_GOLD_B, 0.9)
                    else
                        SetNodeBorder(node, 0.4, 0.35, 0.30, 0.5)
                    end
                end
            end
        end
        if node.isLegacyNode then
            -- The chapter the story sends the player to next is marked selected.
            SM.ForeverWindow.StyleChapterNode(node, isComp, isAct, i == dSelectedChapter,
                thCh ~= nil and select(3, SM.FindNextQuest(data)) == thCh)
        end
    end
end

-- The note over a chapter's quests: the level it needs, or (except on WoW
-- Forever, which keeps only that) its own note, or the quest it waits for.
-- nil for none.
local function ChapterNote(ch)
    local level = ch.requiredLevel
    if level and (UnitLevel("player") or 0) < level then
        return string.format(L["Lock Required Level Format"], level)
    end
    if SM.ForeverWindow then return nil end
    if ch.note then return ch.note end
    local req = ch.prerequisites and SM.GetFirstUnmetChapterPrerequisite(ch)
    if not req then return nil end
    local reqQuest = "|cffffd200" .. (req.name or string.format(L["Quest ID Format"], tostring(req.id))) .. "|r"
    if req.npc then
        return string.format(L["Lock Speak Pick Up Quest Format"], "|cffffd200" .. req.npc .. "|r", reqQuest)
    end
    return string.format(L["Lock Complete Quest Format"], reqQuest)
end

-- The chapter's title (WoW Forever names it on its node only), its summary
-- and its note. Forever keeps the summary of a chapter the player hasn't
-- reached yet to itself, so it doesn't give the story away.
local function ShowChapterHeader(data, ch)
    dChapterTitle:SetText(ch.chapter)
    dChapterTitle:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
    dChapterTitle:SetShown(not SM.ForeverWindow)

    local summary = SM.GetChapterText(ch, "summary")
    if summary and not (SM.ForeverWindow and not SM.IsChapterReached(data, ch)) then
        dChapterSummary:SetText(summary)
        dChapterSummary:Show()
    else
        dChapterSummary:Hide()
    end

    local note = ChapterNote(ch)
    if note then
        dChapterNote:SetText(note)
        dChapterNote:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
        dChapterNote:Show()
    else
        dChapterNote:Hide()
    end
    if SM.ForeverWindow then
        -- The level lock sits under the summary, or right under the track
        -- when the summary is hidden (the hidden title marks the track's foot).
        local above = dChapterSummary:IsShown() and dChapterSummary or dChapterTitle
        dChapterNote:ClearAllPoints()
        dChapterNote:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -8)
        dChapterNote:SetPoint("TOPRIGHT", above, "BOTTOMRIGHT", 0, -8)
    end
end

-- The lowest of the note, summary and title shown, which what follows hangs from.
local function HeaderBottom()
    return dChapterNote:IsShown() and dChapterNote
        or dChapterSummary:IsShown() and dChapterSummary
        or dChapterTitle
end

-- Mark as Viewed for a lore chapter and Mark as Played for a replayable one,
-- under the header; Watched or Played, and disabled, once it's done.
local function ShowMarkViewedButton(data, ch)
    if not (ch.loreOnly or ch.replayable) then
        dMarkViewedBtn:Hide()
        return
    end
    local done, total = SM.GetChapterProgress(ch)
    dMarkViewedBtn:ClearAllPoints()
    dMarkViewedBtn:SetPoint("TOP", HeaderBottom(), "BOTTOM", 0, -14)
    if done == total and total > 0 then
        dMarkViewedBtn:SetText(ch.loreOnly and L["Button Watched"] or L["Button Played"])
        dMarkViewedBtn:SetScript("OnClick", nil)
        dMarkViewedBtn:Disable()
        dMarkViewedBtn:SetAlpha(0.5)
    elseif ch.loreOnly then
        dMarkViewedBtn:SetText(L["Button Mark Viewed"])
        dMarkViewedBtn:SetScript("OnClick", function()
            SM.SetLoreChapterViewed(data.title, ch.chapter)
            LayoutSelectedChapter()
        end)
        dMarkViewedBtn:Enable()
        dMarkViewedBtn:SetAlpha(1.0)
    else
        dMarkViewedBtn:SetText(L["Button Mark Played"])
        dMarkViewedBtn:SetScript("OnClick", function()
            SM.SetChapterPlayed(data.title, ch.chapter)
            LayoutSelectedChapter()
        end)
        dMarkViewedBtn:Enable()
        dMarkViewedBtn:SetAlpha(1.0)
    end
    dMarkViewedBtn:Show()
end

-- The achievement a chapter with quests earns, as a line over its cards (not
-- for a replayable chapter, whose button is all there is). A chapter without
-- quests shows it as a full card instead (ShowAchievementCard).
local function ShowAchievementRow(ch)
    local achID = ch.achievementID
    if not (achID and #ch.quests > 0 and not ch.replayable) then
        dChapterAchievement:Hide()
        return
    end
    local _, achName, _, achDone, _,_,_,_, _, achIcon = GetAchievementInfo(achID)
    if not achName then
        dChapterAchievement:Hide()
        return
    end
    dChapterAchievement.achID = achID
    dChapterAchievement.achieved = achDone
    if achIcon then
        dChapterAchievement.icon:SetTexture(achIcon)
        dChapterAchievement.icon:Show()
    else
        dChapterAchievement.icon:Hide()
    end
    dChapterAchievement.label:SetText(achName)
    if achDone then
        dChapterAchievement.label:SetTextColor(0.45, 0.90, 0.35)
    else
        dChapterAchievement.label:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
    end
    dChapterAchievement:ClearAllPoints()
    dChapterAchievement:SetPoint("TOPLEFT", HeaderBottom(), "BOTTOMLEFT", 0, -8)
    dChapterAchievement:SetPoint("TOPRIGHT", detailChild, "RIGHT", -CP, 0)
    dChapterAchievement:Show()
end

-- The Classic and retail card's look: a check when done, a gold arrow for the
-- quest in the log or the one to do next, faint for a side quest, and a little
-- dimmed for the rest.
local function StyleQuestCard(card, done, current, optional)
    card.icon:SetSize(14, 14)
    card.icon:SetDesaturation(0)
    if done then
        if not SM.SafeSetAtlas(card.icon, "common-icon-checkmark", false) then
            SM.SafeSetTexture(card.icon, "Interface\\Buttons\\UI-CheckBox-Check")
        end
        card.icon:SetVertexColor(0.45, 0.90, 0.35)
        card.icon:Show()
        card.title:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3], 0.8)
        card.npcLabel:SetTextColor(C_BODY[1] * 0.8, C_BODY[2] * 0.8, C_BODY[3] * 0.8, 0.6)
        card:SetAlpha(1.0)
    elseif current then
        SM.SetStoryArrowTexture(card.icon, "right", "money")
        card.icon:SetVertexColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
        card.icon:Show()
        card.title:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3])
        card.npcLabel:SetTextColor(C_BODY[1] * 0.8, C_BODY[2] * 0.8, C_BODY[3] * 0.8, 0.7)
        card:SetAlpha(1.0)
    elseif optional then
        card.icon:Hide()
        card.title:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3], 0.4)
        card.npcLabel:SetTextColor(C_BODY[1] * 0.8, C_BODY[2] * 0.8, C_BODY[3] * 0.8, 0.3)
        card:SetAlpha(0.55)
    else
        card.icon:Hide()
        card.title:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3], 0.6)
        card.npcLabel:SetTextColor(C_BODY[1] * 0.8, C_BODY[2] * 0.8, C_BODY[3] * 0.8, 0.4)
        card:SetAlpha(0.8)
    end
end

-- Fills a quest card with quest q (the i-th of chapter ch) and shows it: its
-- names, what its tooltip says, and its state: done, in the log, passed (a
-- later quest is done), the quest the story sends the player to next, a side
-- quest, locked (with what it waits for) or later.
local function FillQuestCard(card, data, ch, i, q, nextQuestID)
    local qOptional = q.optional == true
    local qInLog = SM.IsQuestEntryInLog(q)
    local qDoneDisplay = (not qInLog) and SM.IsQuestEntryComplete(q)
    local qPassed = (not qInLog) and SM.IsQuestEffectivelyComplete(i, ch.quests)
    local qIsNextRecommended = false
    if nextQuestID then
        for _, questID in ipairs(SM.GetQuestIDs(q)) do
            if questID == nextQuestID then
                qIsNextRecommended = true
                break
            end
        end
    end
    -- Optional quests aren't locked, except one that needs a particular quest
    -- or a reputation level first.
    local lockReason = (not qDoneDisplay and not qInLog and not qPassed
        and (not qOptional or q.afterQuest or q.requiredRep))
        and SM.GetQuestLockReason(data, ch, i) or nil

    card.title:SetText(q.displayName or q.name)
    card.npcLabel:SetText(q.npc or "")
    card.questID = q.id
    card.questEntry = q
    card.questCompleteForClick = qDoneDisplay
    card.storyData = data
    card.tooltipTitle = q.name
    card.tooltipNPC = q.npc
    if qDoneDisplay then
        card.tooltipStatus = "|cff59c746" .. L["Quest Status Completed"] .. "|r"
    elseif qInLog then
        card.tooltipStatus = "|cffffd223" .. L["Quest Status In Progress"] .. "|r"
    elseif qOptional then
        card.tooltipStatus = "|cff808080" .. L["Quest Status Optional"] .. "|r"
    elseif lockReason then
        card.tooltipStatus = "|cff808080" .. L["Quest Status Not Available"] .. "|r"
    else
        card.tooltipStatus = nil
    end
    card.tooltipRequirement = lockReason

    if card.SetLegacyState then
        -- WoW Forever's Legacy cards draw their state themselves.
        card:SetLegacyState((qDoneDisplay and "done") or (qInLog and "active")
            or (qPassed and "passed")
            or (qIsNextRecommended and "next") or (qOptional and "optional")
            or (lockReason and "locked") or "later", data, ch, q)
    else
        StyleQuestCard(card, qDoneDisplay, qInLog or qIsNextRecommended, qOptional)
    end
    card:Show()
end

-- The chapter's quest cards, made as they're needed. A replayable chapter
-- shows none (its button is all there is), and no chapter shows a quest that
-- isn't for this character.
local function ShowQuestCards(data, ch)
    local nextQuest = SM.FindNextQuest(data)
    local nextQuestID = nextQuest and nextQuest.id
    for i, q in ipairs(ch.quests) do
        if not dQuestCards[i] then
            dQuestCards[i] = SM.CreateQuestCard(detailChild)
        end
        local card = dQuestCards[i]
        if ch.replayable or not SM.IsQuestForPlayer(q) or SM.ShouldHideQuest(q) then
            card:Hide()
        else
            FillQuestCard(card, data, ch, i, q, nextQuestID)
        end
    end
    for i = #ch.quests + 1, #dQuestCards do dQuestCards[i]:Hide() end
end

-- A chapter with no quests but an achievement shows it as a full card,
-- cardW wide and centred under the header.
local function ShowAchievementCard(ch, cardW)
    if not (#ch.quests == 0 and ch.achievementID) then
        dChapterAchievementCard:Hide()
        return
    end
    local _, achName, _, achDone, _,_,_,_,_, achIcon = GetAchievementInfo(ch.achievementID)
    if not achName then
        dChapterAchievementCard:Hide()
        return
    end
    dChapterAchievementCard.achievementID = ch.achievementID
    dChapterAchievementCard.icon:SetTexture(achIcon)
    dChapterAchievementCard.icon:SetDesaturated(not achDone)
    dChapterAchievementCard.title:SetText(achName)
    dChapterAchievementCard.title:SetTextColor(
        achDone and C_BODY[1] or C_DIM[1],
        achDone and C_BODY[2] or C_DIM[2],
        achDone and C_BODY[3] or C_DIM[3])
    dChapterAchievementCard:ClearAllPoints()
    dChapterAchievementCard:SetWidth(cardW)
    dChapterAchievementCard:SetPoint("TOP",  HeaderBottom(), "BOTTOM", 0,         -20)
    dChapterAchievementCard:SetPoint("LEFT", detailChild,    "CENTER", -cardW/2,   0)
    dChapterAchievementCard:Show()
end

-- Stacks the quest cards shown under the header and the achievement line,
-- cardW wide, cardGap apart and centred. Returns the last, or nil for none.
local function PlaceQuestCards(ch, cardW, cardGap)
    local prevCard = nil
    for i = 1, #ch.quests do
        local card = dQuestCards[i]
        if card and card:IsShown() then
            card:ClearAllPoints()
            card:SetWidth(cardW)
            if not prevCard then
                local anchor = dChapterAchievement:IsShown() and dChapterAchievement or HeaderBottom()
                card:SetPoint("TOP", anchor, "BOTTOM", 0, -20)
            else
                card:SetPoint("TOP", prevCard, "BOTTOM", 0, -cardGap)
            end
            -- Center horizontally: anchor LEFT relative to detailChild center
            card:SetPoint("LEFT", detailChild, "CENTER", -cardW / 2, 0)
            prevCard = card
        end
    end
    return prevCard
end

-- WoW Forever: a chapter tied to Legacy challenges shows each challenge's
-- own card after its quests (under above, the last quest card, or the
-- header): legacyChallenge for one (a chain's end), or legacyChallenges for
-- several (a profession's skill milestones). A challenge is its IDs, as
-- Forever can list one under two. Returns the last card shown, or above.
local function ShowLegacyChallengeCards(ch, cardW, cardGap, above)
    local challenges = ch.legacyChallenges or (ch.legacyChallenge and { ch.legacyChallenge }) or {}
    local shownChallenges = 0
    for _, ids in ipairs(SM.ForeverWindow and challenges or {}) do
        local legacyID = SM.GetLegacyChallengeID(ids)
        if legacyID then
            shownChallenges = shownChallenges + 1
            local card = dLegacyChallengeCards[shownChallenges]
            if not card then
                card = SM.CreateLegacyChallengeCard(detailChild)
                dLegacyChallengeCards[shownChallenges] = card
            end
            card:SetLegacyChallenge(legacyID)
            card:ClearAllPoints()
            card:SetWidth(cardW)
            if above then
                card:SetPoint("TOP", above, "BOTTOM", 0, -cardGap)
            else
                card:SetPoint("TOP", HeaderBottom(), "BOTTOM", 0, -20)
            end
            card:SetPoint("LEFT", detailChild, "CENTER", -cardW / 2, 0)
            card:Show()
            above = card
        end
    end
    for i = shownChallenges + 1, #dLegacyChallengeCards do dLegacyChallengeCards[i]:Hide() end
    return above
end

-- Fits the page's height to the last card (or the achievement card, or the
-- button) once the frames have settled.
-- For achievement-card-only chapters (no quest cards), the card sits below a
-- word-wrapped FontString whose height may not be resolved on the zero-delay tick.
-- A second pass at 0.1 s gives fonts time to finish layout so GetBottom() is accurate
-- and the card lands within the scroll child's interactive region.
-- NOTE: no SetHeight pre-sizing here — quest cards anchor their LEFT edge to
-- detailChild CENTER, so changing detailChild's height shifts their Y position.
-- The one exception is a page with no height at all: the first open after a
-- reload straight onto this tab (a quest link in chat). Nothing on such a page
-- has a position to measure, so it stayed blank. It gets its least height
-- first, and the measure below fits it.
local function FitScrollHeight(lastCard)
    if (detailChild:GetHeight() or 0) < 1 then
        detailChild:SetHeight(400)
    end
    local scrollAnchor = lastCard
                      or (dChapterAchievementCard:IsShown() and dChapterAchievementCard)
                      or (dMarkViewedBtn:IsShown() and dMarkViewedBtn)

    local function UpdateScrollHeight()
        if not scrollAnchor then return end
        local bot = scrollAnchor:GetBottom()
        local top = detailChild:GetTop()
        if bot and top then
            detailChild:SetHeight(math.max(top - bot + 30, 400))
        end
    end

    C_Timer.After(0, UpdateScrollHeight)

    -- Second pass only needed for achievement-card-only chapters.
    if not lastCard and dChapterAchievementCard:IsShown() then
        C_Timer.After(0.1, function()
            if dChapterAchievementCard:IsShown() then
                UpdateScrollHeight()
            end
        end)
    end
end

LayoutSelectedChapter = function()
    local data = SM.GetCurrentStoryData()
    if not data then return end
    local chapters = SM.GetAllChapters(data)
    local ch = chapters[dSelectedChapter]
    if not ch then return end

    UpdateTrackArrows()
    UpdateTrackNodes(data, chapters)
    ShowChapterHeader(data, ch)
    ShowMarkViewedButton(data, ch)
    ShowAchievementRow(ch)
    ShowQuestCards(data, ch)
    -- On WoW Forever the cards are Legacy's size.
    local cardW = SM.ForeverWindow and SM.LegacyQuestCardWidth or 280
    local cardGap = SM.ForeverWindow and SM.LegacyQuestCardGap or QCARD_GAP
    ShowAchievementCard(ch, cardW)
    local lastCard = PlaceQuestCards(ch, cardW, cardGap)
    lastCard = ShowLegacyChallengeCards(ch, cardW, cardGap, lastCard)
    FitScrollHeight(lastCard)
end
SM.LayoutSelectedChapter = LayoutSelectedChapter

-- Hides the nodes, arrows and cards the track has made so far.
function SM.HideChapterTrack()
    for _, node in ipairs(dTrackNodes) do node:Hide() end
    for _, arrow in ipairs(dTrackArrows) do arrow:Hide() end
    for _, card in ipairs(dQuestCards) do card:Hide() end
    for _, card in ipairs(dLegacyChallengeCards) do card:Hide() end
end

-- Makes the track's frames on the detail page (parent), padding is the
-- page's content padding and buttonTemplate the Begin Story button's
-- template. Returns the frames and sizes ProgressTab.lua lays out, and in
-- elements the ones the Progress tab shows and hides.
function SM.CreateChapterTrack(parent, padding, buttonTemplate)
    detailChild, CP = parent, padding
    SMTooltip = SM.Tooltip
    TRACK_ARROW_GAP = SM.ForeverWindow and SM.ForeverWindow.ChapterArrowGap or 24
    TRACK_STEP = TRACK_NODE_SIZE + TRACK_ARROW_GAP  -- 72px per step

    -- Progress summary (shown at top of progress tab, under hero)
    dProgSummary = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont"))
    dProgSummary:SetJustifyH("CENTER")
    dProgSummary:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3])

    -- ── Track container (persistent, created once) ──────────────────────
    dTrackContainer = CreateFrame("Frame", nil, detailChild)
    dTrackContainer:SetHeight(TRACK_H)
    dTrackContainer:Hide()

    -- Clip frame — full width, fades are done via node alpha instead of overlays
    dTrackClip = CreateFrame("Frame", nil, dTrackContainer)
    dTrackClip:SetClipsChildren(true)
    dTrackClip:SetPoint("TOPLEFT", dTrackContainer, "TOPLEFT", 0, 0)
    dTrackClip:SetPoint("BOTTOMRIGHT", dTrackContainer, "BOTTOMRIGHT", 0, 0)

    -- Inner frame that slides left/right
    dTrackInner = CreateFrame("Frame", nil, dTrackClip)
    dTrackInner:SetPoint("LEFT", dTrackClip, "LEFT", 0, 0)
    dTrackInner:SetHeight(TRACK_H)

    -- Navigation arrows — always visible, navigate between chapters

    -- Left arrow
    dTrackLeftBtn = CreateFrame("Button", nil, dTrackContainer)
    dTrackLeftBtn:SetSize(NAV_ARROW_SIZE + 16, NAV_ARROW_SIZE + 16)
    dTrackLeftBtn:SetPoint("LEFT", dTrackContainer, "LEFT", NAV_ARROW_INSET, 5)
    dTrackLeftBtn:SetFrameLevel(dTrackClip:GetFrameLevel() + 20)
    dTrackLeftTex = dTrackLeftBtn:CreateTexture(nil, "ARTWORK")
    SM.SetStoryArrowTexture(dTrackLeftTex, "left", true)
    dTrackLeftTex:SetSize(NAV_ARROW_SIZE, NAV_ARROW_SIZE)
    dTrackLeftTex:SetPoint("CENTER")
    dTrackLeftTex:SetVertexColor(0.85, 0.75, 0.55)
    dTrackLeftBtn:SetScript("OnEnter", function() dTrackLeftTex:SetVertexColor(1, 0.90, 0.65) end)
    dTrackLeftBtn:SetScript("OnLeave", function() dTrackLeftTex:SetVertexColor(0.85, 0.75, 0.55) end)
    dTrackLeftBtn:SetScript("OnClick", function()
        if dSelectedChapter > 1 then
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            dSelectedChapter = dSelectedChapter - 1
            LayoutSelectedChapter()
            C_Timer.After(0, function() SM.CenterTrackOnSelected(dTrackClip:GetWidth()) end)
        end
    end)

    -- Right arrow
    dTrackRightBtn = CreateFrame("Button", nil, dTrackContainer)
    dTrackRightBtn:SetSize(NAV_ARROW_SIZE + 16, NAV_ARROW_SIZE + 16)
    dTrackRightBtn:SetPoint("RIGHT", dTrackContainer, "RIGHT", -NAV_ARROW_INSET, 5)
    dTrackRightBtn:SetFrameLevel(dTrackClip:GetFrameLevel() + 20)
    dTrackRightTex = dTrackRightBtn:CreateTexture(nil, "ARTWORK")
    SM.SetStoryArrowTexture(dTrackRightTex, "right", true)
    dTrackRightTex:SetSize(NAV_ARROW_SIZE, NAV_ARROW_SIZE)
    dTrackRightTex:SetPoint("CENTER")
    dTrackRightTex:SetVertexColor(0.85, 0.75, 0.55)
    dTrackRightBtn:SetScript("OnEnter", function() dTrackRightTex:SetVertexColor(1, 0.90, 0.65) end)
    dTrackRightBtn:SetScript("OnLeave", function() dTrackRightTex:SetVertexColor(0.85, 0.75, 0.55) end)
    dTrackRightBtn:SetScript("OnClick", function()
        if dSelectedChapter < dTrackChapterCount then
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            dSelectedChapter = dSelectedChapter + 1
            LayoutSelectedChapter()
            C_Timer.After(0, function() SM.CenterTrackOnSelected(dTrackClip:GetWidth()) end)
        end
    end)

    -- Mousewheel on track changes selection
    dTrackContainer:EnableMouseWheel(true)
    dTrackContainer:SetScript("OnMouseWheel", function(_, delta)
        if delta > 0 and dSelectedChapter > 1 then
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            dSelectedChapter = dSelectedChapter - 1
            LayoutSelectedChapter()
            C_Timer.After(0, function() SM.CenterTrackOnSelected(dTrackClip:GetWidth()) end)
        elseif delta < 0 and dSelectedChapter < dTrackChapterCount then
            PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
            dSelectedChapter = dSelectedChapter + 1
            LayoutSelectedChapter()
            C_Timer.After(0, function() SM.CenterTrackOnSelected(dTrackClip:GetWidth()) end)
        end
    end)

    -- Chapter title + summary below track
    dChapterTitle = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont_Huge"))
    dChapterTitle:SetJustifyH("CENTER")
    dChapterTitle:Hide()

    dChapterSummary = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont"))
    dChapterSummary:SetJustifyH("LEFT"); dChapterSummary:SetSpacing(4); dChapterSummary:SetWordWrap(true)
    dChapterSummary:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3])
    dChapterSummary:Hide()

    -- Chapter note — shown for prerequisite, gated, and manual viewed/played guidance.
    dChapterNote = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont_Shadow_Small"))
    dChapterNote:SetJustifyH("LEFT"); dChapterNote:SetSpacing(3); dChapterNote:SetWordWrap(true)
    dChapterNote:SetTextColor(1.0, 0.82, 0.35)
    dChapterNote:Hide()

    -- Mark as Viewed button — shown for loreOnly chapters (same template as story CTA)
    dMarkViewedBtn = CreateFrame("Button", nil, detailChild, buttonTemplate)
    dMarkViewedBtn:SetSize(240, 40)
    dMarkViewedBtn:SetText(L["Button Mark Viewed"])
    dMarkViewedBtn:Hide()

    -- Achievement reward line — clickable, shown when a chapter has an achievementID
    dChapterAchievement = CreateFrame("Button", nil, detailChild)
    dChapterAchievement:SetHeight(18)
    dChapterAchievement:Hide()
    do
        local icon = dChapterAchievement:CreateTexture(nil, "ARTWORK")
        icon:SetSize(16, 16)
        icon:SetPoint("LEFT", dChapterAchievement, "LEFT", 0, -1)
        dChapterAchievement.icon = icon

        local label = SM.NoShadow(dChapterAchievement:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"))
        label:SetPoint("LEFT", icon, "RIGHT", 5, 0)
        label:SetJustifyH("LEFT")
        dChapterAchievement.label = label

        dChapterAchievement:SetScript("OnClick", function(self)
            if self.achID then
                if AchievementFrame_ShowAchievement then
                    AchievementFrame_ShowAchievement(self.achID)
                elseif AchievementFrame then
                    ShowUIPanel(AchievementFrame)
                else
                    ToggleAchievementFrame()
                end
            end
        end)
        dChapterAchievement:SetScript("OnEnter", function(self)
            self.label:SetTextColor(1, 1, 0.6)
        end)
        dChapterAchievement:SetScript("OnLeave", function(self)
            if self.achieved then
                self.label:SetTextColor(0.45, 0.90, 0.35)
            else
                self.label:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
            end
        end)
    end

    dChapterAchievementCard = SM.CreateAchievementRow(detailChild)
    dChapterAchievementCard:Hide()

    return {
        dProgSummary = dProgSummary,
        dTrackContainer = dTrackContainer,
        dTrackClip = dTrackClip,
        dTrackInner = dTrackInner,
        dTrackNodes = dTrackNodes,
        dTrackArrows = dTrackArrows,
        dTrackLeftBtn = dTrackLeftBtn,
        dTrackRightBtn = dTrackRightBtn,
        dChapterTitle = dChapterTitle,
        dChapterSummary = dChapterSummary,
        dChapterNote = dChapterNote,
        dChapterAchievement = dChapterAchievement,
        dChapterAchievementCard = dChapterAchievementCard,
        dMarkViewedBtn = dMarkViewedBtn,
        dQuestCards = dQuestCards,
        RING_GREEN = { RING_GREEN_R, RING_GREEN_G, RING_GREEN_B },
        RING_GOLD = { RING_GOLD_R, RING_GOLD_G, RING_GOLD_B },
        TRACK_NODE_SIZE = TRACK_NODE_SIZE,
        TRACK_ARROW_GAP = TRACK_ARROW_GAP,
        TRACK_STEP = TRACK_STEP,
        TRACK_H = TRACK_H,
        QCARD_GAP = QCARD_GAP,
        elements = { dProgSummary, dTrackContainer, dChapterTitle, dChapterSummary, dChapterNote, dChapterAchievement, dChapterAchievementCard, dMarkViewedBtn },
    }
end
