local addonName, SM = ...
local L = SM.L

-- Exposed for Code/Core/Progress.lua so lore/replayable chapter progress can read
-- the selected story without coupling that module to the UI implementation.
local currentStoryData = nil  -- assigned by UpdateStoryDetail
function SM.GetCurrentStoryData()
    return currentStoryData
end
function SM.SetCurrentStoryData(data)
    currentStoryData = data
end

local allQuestlines = SM.GetAllQuestlines()

function SM.AreAllStoriesFinished()
    if #allQuestlines == 0 then return false end
    for _, data in ipairs(allQuestlines) do
        if not SM.IsStoryFinished(data) then
            return false
        end
    end
    return true
end

-- Whether the start page shows its all-finished version (the intro's
-- closing words, the Forever letter written once every story is done).
-- /sm letter done or first previews one version for the session, and
-- /sm letter auto ends the preview (SM.introPreview).
function SM.ShowFinishedIntro()
    if SM.introPreview then return SM.introPreview == "done" end
    return SM.AreAllStoriesFinished()
end


-- ============================================================================
-- Story Mode Window  —  Trading-Post-style clean dark panels
-- ============================================================================

local SMTooltip = SM.Tooltip
local C_BODY = SM.UIColors.body
local C_GOLD = SM.UIColors.gold
local C_DIM = SM.UIColors.dim
local C_DIVIDER = SM.UIColors.divider
local SOLID = SM.SOLID_TEXTURE
local STORYMODE_BG_TEXTURE = SM.StoryModeBgTexture
local STORYMODE_LAYOUT_TEXTURE = SM.StoryModeLayoutTexture
local COVER_FADE_MASK_TEXTURE = SM.CoverFadeMaskTexture
local HERITAGE_ICON_BY_RACE = SM.HeritageIconByRace
local HERITAGE_ICON_FALLBACK = SM.HeritageIconFallback

local FRAME_W  = 1012
local FRAME_H  = 550
local LEFT_W   = 274
local GAP      = 6
local RIGHT_W  = 732   -- FRAME_W - LEFT_W - GAP
local HEADER_H = 68

-- ════════════════════════════════════════════════════════════════════════════
-- Outer container  (invisible, handles dragging + ESC close)
-- ════════════════════════════════════════════════════════════════════════════

-- On WoW Forever the window is built like Forever's own windows
-- (ForeverWindow.lua); the sections below go where its layout says.
local storyFrame, skinLayout
if SM.ForeverWindow then
    storyFrame, skinLayout = SM.ForeverWindow.Create("StoryModeFrame")
end
if skinLayout then
    LEFT_W, RIGHT_W, FRAME_H, GAP, HEADER_H = skinLayout.listW, skinLayout.detailW, skinLayout.detailH, 0, skinLayout.headerH
else
    storyFrame = CreateFrame("Frame", "StoryModeFrame", UIParent)
    storyFrame:SetSize(FRAME_W, FRAME_H)
end
storyFrame:SetPoint("CENTER")
storyFrame:SetMovable(true); storyFrame:EnableMouse(true)
storyFrame:RegisterForDrag("LeftButton")
storyFrame:SetScript("OnDragStart", storyFrame.StartMoving)
storyFrame:SetScript("OnDragStop",  storyFrame.StopMovingOrSizing)
storyFrame:SetFrameStrata("HIGH")
storyFrame:Hide()
function SM.GetStoryModeFrame() return storyFrame end
tinsert(UISpecialFrames, "StoryModeFrame")

-- ════════════════════════════════════════════════════════════════════════════
-- Left section  (274 × 550, card list)
-- ════════════════════════════════════════════════════════════════════════════

local leftSection = CreateFrame("Frame", nil, storyFrame)
if skinLayout then
    leftSection:SetSize(LEFT_W, skinLayout.listH)
    leftSection:SetPoint("TOPLEFT", skinLayout.anchor, "TOPLEFT", skinLayout.listX, -skinLayout.listTop)
else
    leftSection:SetSize(LEFT_W, FRAME_H)
    leftSection:SetPoint("TOPLEFT", storyFrame, "TOPLEFT", 0, 0)
end
SM.CreateStoryPanel(leftSection)

-- Scrollable card list (no scrollbar — mousewheel only). On the Forever
-- window it fills its column, which ForeverWindow.lua fits to the frame.
local leftScrollTopInset = skinLayout and 0 or SM.PanelScrollTopInset - (SM.IsMainlineClient() and 2 or 0)
local leftScrollBottomInset = skinLayout and 0 or SM.PanelScrollBottomInset - (SM.IsMainlineClient() and 2 or 0)
-- The Forever window shows a scroll bar right of the list, as Legacy's
-- category list does; elsewhere the list scrolls with the mouse wheel only.
local leftScrollRight = skinLayout and 20 or 12
local leftScroll = CreateFrame("ScrollFrame", nil, leftSection, "ScrollFrameTemplate")
leftScroll:SetPoint("TOPLEFT",     leftSection, "TOPLEFT",     12, -leftScrollTopInset)
leftScroll:SetPoint("BOTTOMRIGHT", leftSection, "BOTTOMRIGHT", -leftScrollRight, leftScrollBottomInset)
if leftScroll.ScrollBar then
    if skinLayout then
        -- Same spacing as the detail's scroll bar: 8 below the gold line, 6
        -- above the frame's bottom border.
        leftScroll.ScrollBar:ClearAllPoints()
        leftScroll.ScrollBar:SetPoint("TOPLEFT", leftScroll, "TOPRIGHT", 2, -8)
        leftScroll.ScrollBar:SetPoint("BOTTOMLEFT", leftScroll, "BOTTOMRIGHT", 2, 6)
        leftScroll:HookScript("OnScrollRangeChanged", function(self)
            C_Timer.After(0, function() SM.UpdateScrollbarVisibility(self) end)
        end)
    else
        leftScroll.ScrollBar:Hide()
    end
end
local leftChild = CreateFrame("Frame", nil, leftScroll)
leftChild:SetWidth(LEFT_W - 12 - leftScrollRight)
leftScroll:SetScrollChild(leftChild)
SM.LeftScroll = leftScroll
SM.LeftStoryChild = leftChild
-- The Forever window searches and filters the list from a bar above it, as
-- Legacy's challenge list does (StoryList.lua).
if skinLayout and SM.CreateStoryListFilterBar then
    SM.CreateStoryListFilterBar(leftSection, leftScrollRight)
end
SM.LeftWidth = LEFT_W - (leftScrollRight - 12)  -- LeftContextPanel takes 24 off for the insets
SM.LeftPanelMode = "story"
SM.LeftStoryScrollOffset = 0
SM.EnableMouseWheelScroll(leftScroll)
SM.LeftContextChild = CreateFrame("Frame", nil, leftScroll)
SM.LeftContextChild:SetWidth(LEFT_W - 12 - leftScrollRight)
SM.LeftContextChild:Hide()
SM.InitializeLeftContextPanel()

-- ════════════════════════════════════════════════════════════════════════════
-- Right section  (732 × 550, header + detail)
-- ════════════════════════════════════════════════════════════════════════════

local rightSection = CreateFrame("Frame", nil, storyFrame)
rightSection:SetSize(RIGHT_W, FRAME_H)
if skinLayout then
    rightSection:SetPoint("TOPLEFT", skinLayout.anchor, "TOPLEFT", skinLayout.detailX, -skinLayout.detailTop)
else
    rightSection:SetPoint("TOPLEFT", leftSection, "TOPRIGHT", GAP, 0)
end
SM.CreateStoryPanel(rightSection)

-- ── Close button (standard Blizzard X) ──────────────────────────────────────
local closeBtn = CreateFrame("Button", nil, rightSection, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", rightSection, "TOPRIGHT", -4, -4)
closeBtn:SetScript("OnClick", function() storyFrame:Hide() end)
if skinLayout then closeBtn:Hide() end  -- the portrait frame has its own
-- The gamepad's B button clicks the window's CloseButton.
storyFrame.CloseButton = storyFrame.CloseButton or closeBtn

-- ── Right header  (68px, title + selected story name) ────────────────────────
local rightHeader = CreateFrame("Frame", nil, rightSection)
rightHeader:SetPoint("TOPLEFT",  rightSection, "TOPLEFT",  0, 0)
rightHeader:SetPoint("TOPRIGHT", rightSection, "TOPRIGHT", 0, 0)
rightHeader:SetHeight(HEADER_H)

-- Tab labels
local tabStoryLabel = SM.NoShadow(rightHeader:CreateFontString(nil, "OVERLAY", "QuestFont_Large"))
tabStoryLabel:SetPoint("LEFT", rightHeader, "LEFT", 56, 0)
tabStoryLabel:SetPoint("BOTTOM", rightHeader, "BOTTOM", 0, 18)
tabStoryLabel:SetText(L["Tab Adventure"])
tabStoryLabel:SetTextColor(1, 1, 1)

local tabProgressLabel = SM.NoShadow(rightHeader:CreateFontString(nil, "OVERLAY", "QuestFont_Large"))
tabProgressLabel:SetPoint("LEFT", tabStoryLabel, "RIGHT", 24, 0)
tabProgressLabel:SetPoint("BOTTOM", rightHeader, "BOTTOM", 0, 18)
tabProgressLabel:SetText(L["Tab Progress"])
tabProgressLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])

-- Clickable hit areas over tab labels
local tabStoryHit = CreateFrame("Button", nil, rightHeader)
tabStoryHit:SetPoint("TOPLEFT", tabStoryLabel, "TOPLEFT", -4, 4)
tabStoryHit:SetPoint("BOTTOMRIGHT", tabStoryLabel, "BOTTOMRIGHT", 4, -4)

local tabProgressHit = CreateFrame("Button", nil, rightHeader)
tabProgressHit:SetPoint("TOPLEFT", tabProgressLabel, "TOPLEFT", -4, 4)
tabProgressHit:SetPoint("BOTTOMRIGHT", tabProgressLabel, "BOTTOMRIGHT", 4, -4)

local tabJournalLabel = SM.NoShadow(rightHeader:CreateFontString(nil, "OVERLAY", "QuestFont_Large"))
tabJournalLabel:SetPoint("LEFT", tabProgressLabel, "RIGHT", 24, 0)
tabJournalLabel:SetPoint("BOTTOM", rightHeader, "BOTTOM", 0, 18)
tabJournalLabel:SetText(L["Tab Journal"])
tabJournalLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])

local tabJournalHit = CreateFrame("Button", nil, rightHeader)
tabJournalHit:SetPoint("TOPLEFT", tabJournalLabel, "TOPLEFT", -4, 4)
tabJournalHit:SetPoint("BOTTOMRIGHT", tabJournalLabel, "BOTTOMRIGHT", 4, -4)

-- Secret tab: only shown for stories with data.secretTab once the player's
-- Scarlet kill tally has revealed it (see Events.lua).
local C_SCARLET = { 0.90, 0.16, 0.16 }
local tabScarletLabel = SM.NoShadow(rightHeader:CreateFontString(nil, "OVERLAY", "QuestFont_Large"))
tabScarletLabel:SetPoint("LEFT", tabJournalLabel, "RIGHT", 24, 0)
tabScarletLabel:SetPoint("BOTTOM", rightHeader, "BOTTOM", 0, 18)
tabScarletLabel:SetText(L["Tab Scarlet Crusader"])
tabScarletLabel:SetTextColor(C_SCARLET[1], C_SCARLET[2], C_SCARLET[3])
tabScarletLabel:Hide()

local tabScarletHit = CreateFrame("Button", nil, rightHeader)
tabScarletHit:SetPoint("TOPLEFT", tabScarletLabel, "TOPLEFT", -4, 4)
tabScarletHit:SetPoint("BOTTOMRIGHT", tabScarletLabel, "BOTTOMRIGHT", 4, -4)
tabScarletHit:Hide()

local activeTab = "story"

-- Kept for backward compat in UpdateStoryDetail
local smHeaderSub = SM.NoShadow(rightHeader:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"))
smHeaderSub:SetPoint("RIGHT", rightHeader, "RIGHT", -56, 0)
smHeaderSub:SetPoint("BOTTOM", rightHeader, "BOTTOM", 0, 18)
smHeaderSub:SetTextColor(C_DIM[1], C_DIM[2], C_DIM[3])
smHeaderSub:SetJustifyH("RIGHT")

-- Divider at bottom of header
local headerDiv = SM.CreateMajorDivider(rightSection)
headerDiv:SetPoint("LEFT",  rightHeader, "BOTTOMLEFT",  28, 0)
headerDiv:SetPoint("RIGHT", rightHeader, "BOTTOMRIGHT", -36, 0)
if skinLayout then
    -- The Forever window has side tabs and a progress bar in the header band
    -- instead (ForeverWindow.lua); the band keeps its height above the detail.
    headerDiv:Hide()
    rightHeader:Hide()
end

-- ── Tab container  (fills right section below header) ────────────────────────
-- Anchored to the section, not to the header's bottom: the Forever window's
-- header is 0 high, and WoW treats a 0 height as no size, so a frame hung
-- from its bottom never gets placed and the whole detail pane disappears.
local tabContainer = CreateFrame("Frame", nil, rightSection)
tabContainer:SetPoint("TOPLEFT",     rightSection, "TOPLEFT",     0, -HEADER_H)
tabContainer:SetPoint("BOTTOMRIGHT", rightSection, "BOTTOMRIGHT", 0,  0)

-- ════════════════════════════════════════════════════════════════════════════
-- Detail pane  (scrollable, lives inside tabContainer)
-- ════════════════════════════════════════════════════════════════════════════

local detailScrollTemplate = (SM.IsMainlineClient()) and "ScrollFrameTemplate" or "UIPanelScrollFrameTemplate"
local detailScrollName = (SM.IsMainlineClient()) and nil or "StoryModeDetailScrollFrame"
local detailScrollBottomInset = skinLayout and 0 or SM.PanelScrollBottomInset - (SM.IsMainlineClient() and 2 or 0)
local detailScroll = CreateFrame("ScrollFrame", detailScrollName, tabContainer, detailScrollTemplate)
detailScroll:SetPoint("TOPLEFT",     tabContainer, "TOPLEFT",      2,  -2)
detailScroll:SetPoint("BOTTOMRIGHT", tabContainer, "BOTTOMRIGHT", -2, detailScrollBottomInset)
local detailChild = CreateFrame("Frame", nil, detailScroll)
detailChild:SetWidth(RIGHT_W)
detailScroll:SetScrollChild(detailChild)
function SM.GetDetailChild() return detailChild end
SM.EnableMouseWheelScroll(detailScroll)

-- The start page and the Story tab are as tall as it takes to reach their
-- last element. Text there can settle a moment after the page is laid out,
-- most of all on the first open after a reload, so the page is measured again
-- a few times; a measure taken before the page is laid out is thrown away.
local pageEnd = { serial = 0 }
local PAGE_END_REMEASURE = { 0, 0.1, 0.5, 1.5 }
local function FitPageToEnd(serial)
    if serial ~= pageEnd.serial or not pageEnd.target then return end
    local top, bottom = detailChild:GetTop(), pageEnd.target:GetBottom()
    if not (top and bottom) then return end
    local height = top - bottom
    if height ~= height or height <= 0 or height > 20000 then return end
    detailChild:SetHeight(math.max(height + pageEnd.padding, pageEnd.minHeight))
end

-- Makes the page end padding below target, at least minHeight tall. nil
-- stops it, for pages that set their own height.
function SM.FitDetailPageTo(target, padding, minHeight)
    pageEnd.serial = pageEnd.serial + 1
    pageEnd.target, pageEnd.padding, pageEnd.minHeight = target, padding or 0, minHeight or 0
    if not target then return end
    -- On a fresh load the page has no height yet, and nothing on a page with
    -- no height has a position to measure, so it would stay blank. Give it
    -- its least height first; the measures below then fit it.
    if (detailChild:GetHeight() or 0) < pageEnd.minHeight then
        detailChild:SetHeight(math.max(pageEnd.minHeight, 1))
    end
    local serial = pageEnd.serial
    FitPageToEnd(serial)
    for _, delay in ipairs(PAGE_END_REMEASURE) do
        C_Timer.After(delay, function() FitPageToEnd(serial) end)
    end
end

-- Move scrollbar inside the panel. Classic uses the options/settings scroll art.
local detailScrollbar = SM.GetScrollBar(detailScroll)
if detailScrollbar then
    if skinLayout then
        -- Just outside the detail pane, where the Legacy page puts its scroll
        -- bar, level with the list's (the pane starts 1 lower than the list).
        detailScrollbar:ClearAllPoints()
        detailScrollbar:SetPoint("TOPLEFT",    detailScroll, "TOPRIGHT",    6, -7)
        detailScrollbar:SetPoint("BOTTOMLEFT", detailScroll, "BOTTOMRIGHT", 6,  6)
    elseif SM.IsMainlineClient() then
        detailScrollbar:ClearAllPoints()
        detailScrollbar:SetPoint("TOPRIGHT",    detailScroll, "TOPRIGHT",    -10, -16)
        detailScrollbar:SetPoint("BOTTOMRIGHT", detailScroll, "BOTTOMRIGHT", -10,  16)
    else
        detailScrollbar:Hide()
    end
    detailScroll:HookScript("OnScrollRangeChanged", function(self)
        C_Timer.After(0, function() SM.UpdateScrollbarVisibility(self) end)
    end)
    SM.UpdateScrollbarVisibility(detailScroll)
end

local DP  = 32   -- divider padding (left/right)
local CP  = SM.ForeverWindow and 40 or 80   -- content padding (left/right); the Forever window's detail is narrower

-- ── Intro (visible when no story is selected) ──────────────────────────────
local INTRO = {
    top = -18,
    textGap = 40,
    coverMaxW = 1200,
    coverAspectW = 0.67,
    coverAspectH = 0.17,
    bgAspectW = 1774,
    bgAspectH = 887,
    layoutAspectW = 1536,
    layoutAspectH = 1024,
    layoutScale = 0.5,
    coverMaskVisibleX = 432 / 512,
}

function SM.SetCenteredCoverTexCoord(texture, sourceW, sourceH, targetW, targetH)
    if not texture or not sourceW or not sourceH or not targetW or not targetH
        or sourceW <= 0 or sourceH <= 0 or targetW <= 0 or targetH <= 0 then
        return
    end

    local sourceAspect = sourceW / sourceH
    local targetAspect = targetW / targetH
    if targetAspect < sourceAspect then
        local visibleW = targetAspect / sourceAspect
        local left = (1 - visibleW) / 2
        texture:SetTexCoord(left, 1 - left, 0, 1)
    else
        local visibleH = sourceAspect / targetAspect
        local top = (1 - visibleH) / 2
        texture:SetTexCoord(0, 1, top, 1 - top)
    end
end

local function AddCoverFadeMask(parent, texture, maskAnchor)
    if not parent or not texture then return nil end
    local mask = parent:CreateMaskTexture()
    mask:SetTexture(COVER_FADE_MASK_TEXTURE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(maskAnchor or texture)
    texture:AddMaskTexture(mask)
    return mask
end

local introCoverFrame = CreateFrame("Frame", nil, detailChild)
introCoverFrame:Hide()

local introCoverTexture = introCoverFrame:CreateTexture(nil, "ARTWORK")
introCoverTexture:SetPoint("CENTER")
introCoverTexture:SetTexture(STORYMODE_BG_TEXTURE)
introCoverTexture:SetTexCoord(0, 1, 0, 1)
introCoverTexture:SetVertexColor(0.8, 0.8, 0.8)  -- dimmed a little, so the logo stands out
AddCoverFadeMask(introCoverFrame, introCoverTexture, introCoverFrame)

local introCoverLayout = introCoverFrame:CreateTexture(nil, "OVERLAY")
introCoverLayout:SetPoint("CENTER")
introCoverLayout:SetTexture(STORYMODE_LAYOUT_TEXTURE)
introCoverLayout:SetTexCoord(0, 1, 0, 1)

-- The logo's file is 1536 pixels wide but shows far smaller, and the game
-- shrinks it by skipping pixels, which leaves jagged edges. Copies shrunk
-- ahead of time with an area filter (storymode_layout_<width>) are used
-- instead: the smallest one at least as wide as the logo is on screen.
local LOGO_WIDTHS = { 512, 768, 1024 }
local function LogoTextureFor(width)
    local screenH = GetPhysicalScreenSize and select(2, GetPhysicalScreenSize())
    local pixels = width * introCoverFrame:GetEffectiveScale() * ((screenH or 768) / 768)
    for _, size in ipairs(LOGO_WIDTHS) do
        if size >= pixels then return STORYMODE_LAYOUT_TEXTURE .. "_" .. size end
    end
    return STORYMODE_LAYOUT_TEXTURE
end

local introText = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont"))
introText:SetJustifyH("LEFT"); introText:SetSpacing(5)
introText:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3])
introText:SetText(L["Intro Text"])
introText:Hide()

-- The Forever window draws its own start page (ForeverStartPage.lua: a journal
-- page with the welcome and the settings) in place of the cover; introText
-- stays hidden there and only holds the text it shows.
local ownStartPage = SM.ForeverWindow and SM.ForeverWindow.HasStartPage and SM.ForeverWindow.HasStartPage() or false

local function SetIntroVisible(show)
    introCoverFrame:SetShown(show and not ownStartPage)
    introText:SetShown(show and not ownStartPage)
    if ownStartPage then
        if show and SM.HideJournalPageText then SM.HideJournalPageText() end
        SM.ForeverWindow.ShowStartPage(show)
    end
    if not show then SM.FitDetailPageTo(nil) end
end

SetIntroVisible(false)

local function LayoutIntro()
    if ownStartPage then
        SM.FitDetailPageTo(SM.ForeverWindow.LayoutStartPage(detailChild, CP), 24, 400)
        return
    end
    local w = detailChild:GetWidth()
    local contentW = w - CP * 2
    local visibleTargetW = math.min(INTRO.coverMaxW, contentW)
    if visibleTargetW < 360 then visibleTargetW = 360 end
    local coverW = visibleTargetW / INTRO.coverMaskVisibleX
    local coverH = coverW * (INTRO.coverAspectH / INTRO.coverAspectW)
    local hBleed = (coverW - visibleTargetW) / 2

    introCoverFrame:ClearAllPoints()
    introCoverFrame:SetPoint("TOPLEFT", detailChild, "TOPLEFT", CP - hBleed, INTRO.top)
    introCoverFrame:SetSize(coverW, coverH)
    introCoverTexture:SetSize(coverW, coverH)
    SM.SetCenteredCoverTexCoord(introCoverTexture, INTRO.bgAspectW, INTRO.bgAspectH, coverW, coverH)
    local layoutW = coverW * INTRO.layoutScale
    introCoverLayout:SetTexture(LogoTextureFor(layoutW))
    introCoverLayout:SetSize(layoutW, layoutW * (INTRO.layoutAspectH / INTRO.layoutAspectW))
    introCoverLayout:SetTexCoord(0, 1, 0, 1)

    introText:ClearAllPoints()
    introText:SetPoint("TOPLEFT",  detailChild, "TOPLEFT",  CP, -(coverH + INTRO.textGap))
    introText:SetPoint("TOPRIGHT", detailChild, "TOPRIGHT", -CP, -(coverH + INTRO.textGap))
    if contentW > 20 then introText:SetWidth(contentW) end

    SM.FitDetailPageTo(introText, 40, 400)
end

-- ══════════════════════════════════════════════════════════════════════════════
-- Detail view — centered portrait hero + clean sections
-- ══════════════════════════════════════════════════════════════════════════════

local HERO_ICON = 96

-- ── Hero: centered circular portrait + title below (shared across tabs) ─────
local heroFrame = CreateFrame("Frame", nil, detailChild)
heroFrame:SetPoint("TOPLEFT",  detailChild, "TOPLEFT",  0, 0)
heroFrame:SetPoint("TOPRIGHT", detailChild, "TOPRIGHT", 0, 0)
heroFrame:SetHeight(HERO_ICON + 60)  -- icon + gap + title

local heroPort = CreateFrame("Frame", nil, heroFrame)
heroPort:SetSize(HERO_ICON, HERO_ICON)
heroPort:SetPoint("TOP", heroFrame, "TOP", 0, -30)

local heroIcon = heroPort:CreateTexture(nil, "ARTWORK")
heroIcon:SetSize(HERO_ICON - 8, HERO_ICON - 8)
heroIcon:SetPoint("CENTER")
heroIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
heroIcon:SetTexelSnappingBias(0)
heroIcon:SetSnapToPixelGrid(false)

local heroMask = heroPort:CreateMaskTexture()
heroMask:SetTexture("Interface/CHARACTERFRAME/TempPortraitAlphaMask",
    "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
heroMask:SetAllPoints(heroIcon)
heroIcon:AddMaskTexture(heroMask)

local heroRing = heroPort:CreateTexture(nil, "OVERLAY")
if not SM.SafeSetAtlas(heroRing, "ui-frame-genericplayerchoice-portrait-border", false) then
    heroRing:Hide()
end
heroRing:SetPoint("TOPLEFT",     heroIcon, "TOPLEFT",     -3,  3)
heroRing:SetPoint("BOTTOMRIGHT", heroIcon, "BOTTOMRIGHT",  3, -3)
heroRing:SetVertexColor(1.0, 0.82, 0.5)
heroRing:SetAlpha(0.85)

local dTitle = SM.NoShadow(heroFrame:CreateFontString(nil, "OVERLAY", "QuestFont_Huge"))
dTitle:SetPoint("TOP", heroPort, "BOTTOM", 0, -12)
dTitle:SetJustifyH("CENTER"); dTitle:SetWordWrap(false)
dTitle:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])

local ADVENTURE_COVER = SM.AdventureCover
-- The Adventure tab's cover (AdventureCover.lua builds and fills it).
local adventureCoverFrame = SM.CreateAdventureCover(detailChild)
local aCoverFrame = adventureCoverFrame.frame

-- ════════════════════════════════════════════════════════════════════════════
-- STORY TAB elements
-- ════════════════════════════════════════════════════════════════════════════

-- Story intro paragraph
local sIntro = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont"))
sIntro:SetJustifyH("LEFT"); sIntro:SetSpacing(4); sIntro:SetWordWrap(true)
sIntro:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3])

-- CTA button on story tab (big red Trading Post style)
-- The visible button is a standard Button so it can anchor freely to
-- FontStrings during layout. An invisible action button (sTrackBtnSecure,
-- created further below) sits on top of it; that overlay is what receives
-- the click and runs the tracking calls (OpenWorldMap / AddQuestWatch /
-- SetSuperTracked* / SetUserWaypoint) through its macro, away from
-- Blizzard's quest-reward money-frame path.
-- Where the world map is restricted, the button itself is also an action
-- button that opens the map on the quest it tracks, as quest cards do
-- (Map buttons, QuestCard.lua); the overlay, where it's used, sits on top.
local sTrackBtnTemplate = C_XMLUtil and C_XMLUtil.GetTemplateInfo
    and C_XMLUtil.GetTemplateInfo("SharedButtonLargeTemplate")
    and "SharedButtonLargeTemplate" or "UIPanelButtonTemplate"
local sTrackBtnMapTemplate, sTrackBtnOpensMap = SM.MapButtonTemplate(sTrackBtnTemplate)
local sTrackBtn = CreateFrame("Button", nil, detailChild, sTrackBtnMapTemplate)
if sTrackBtnOpensMap then SM.SetUpMapButton(sTrackBtn) end
sTrackBtn:SetSize(240, 40)
sTrackBtn:SetText(L["Button Begin Story"])
sTrackBtn:RegisterForClicks("AnyUp")
sTrackBtn.lockReason = nil

-- Pending action queued by PreClick; consumed by the overlay's macro.
local pendingSecureTrack = nil
function SM.QueueSecureTrack(data, quest)
    pendingSecureTrack = { data = data, quest = quest }
end

-- Called from the macro via /run. Code run by /run is tainted like any addon
-- code, so this doesn't make the tracking calls secure; where the world map
-- is restricted, Tracking.lua keeps them off the map instead
-- (SM.MapIsRestricted). SM.ExecuteTrackButton resolves at call time.
function StoryMode_ExecuteSecureTrack()
    local pending = pendingSecureTrack
    pendingSecureTrack = nil
    if not pending then return end
    SM.ExecuteTrackButton(pending.data, pending.quest)
end

-- Invisible action button over sTrackBtn, parented to detailChild.
-- InsecureActionButtonTemplate, not SecureActionButtonTemplate: the secure
-- one is a protected frame, and a protected frame makes its parents
-- protected too, so in combat the whole window (this page, its scroll
-- frame, the window itself) could no longer be hidden, sized or placed.
-- Hiding the window as combat starts, and background layouts in combat,
-- then failed with "Interface action failed because of an AddOn". The
-- insecure one acts only out of combat, which is all this button needs:
-- the window closes when combat starts and can't open during it.
-- SM.SyncSecureOverlay() places it over sTrackBtn from sTrackBtn's rect
-- after every layout pass.
local sTrackBtnSecure = CreateFrame("Button", "StoryModeTrackButton", detailChild, "InsecureActionButtonTemplate")
sTrackBtnSecure:SetSize(240, 40)
sTrackBtnSecure:SetPoint("TOPLEFT", detailChild, "TOPLEFT", 0, 0)
sTrackBtnSecure:RegisterForClicks("AnyUp")
sTrackBtnSecure:SetAttribute("type", "macro")
sTrackBtnSecure:SetAttribute("macrotext", "/run StoryMode_ExecuteSecureTrack()")
sTrackBtnSecure:SetFrameLevel((sTrackBtn:GetFrameLevel() or 0) + 5)
sTrackBtnSecure:Hide()

function SM.SyncSecureOverlay()
    if not sTrackBtnSecure.isActive or not sTrackBtn:IsShown() then
        sTrackBtnSecure:Hide()
        return
    end
    local btnLeft, btnTop = sTrackBtn:GetLeft(), sTrackBtn:GetTop()
    local parLeft, parTop = detailChild:GetLeft(), detailChild:GetTop()
    if not (btnLeft and btnTop and parLeft and parTop) then return end
    sTrackBtnSecure:ClearAllPoints()
    sTrackBtnSecure:SetPoint("TOPLEFT", detailChild, "TOPLEFT",
        btnLeft - parLeft, btnTop - parTop)
    sTrackBtnSecure:SetSize(sTrackBtn:GetWidth(), sTrackBtn:GetHeight())
    sTrackBtnSecure:Show()
end

function SM.SetSecureOverlayActive(active)
    pendingSecureTrack = nil
    sTrackBtnSecure.isActive = active == true
    if not active then
        sTrackBtnSecure:SetScript("PreClick", nil)
        sTrackBtnSecure:Hide()
    else
        SM.SyncSecureOverlay()
    end
end

-- Re-sync when sTrackBtn resizes (content fonts reflowing, etc.).
-- Layout code calls SM.SyncSecureOverlay() explicitly after re-anchoring.
sTrackBtn:HookScript("OnSizeChanged", SM.SyncSecureOverlay)
sTrackBtn:HookScript("OnShow", SM.SyncSecureOverlay)

-- Forward hover events to the visible button so its template highlight and
-- lock-reason tooltip keep working while the overlay sits on top.
sTrackBtnSecure:SetScript("OnEnter", function()
    sTrackBtn:LockHighlight()
    local fn = sTrackBtn:GetScript("OnEnter")
    if fn then fn(sTrackBtn) end
end)
sTrackBtnSecure:SetScript("OnLeave", function()
    sTrackBtn:UnlockHighlight()
    local fn = sTrackBtn:GetScript("OnLeave")
    if fn then fn(sTrackBtn) end
end)
sTrackBtn:SetScript("OnEnter", function(self)
    if self.lockReason then
        SMTooltip:SetOwner(self, "ANCHOR_RIGHT")
        SMTooltip:ClearLines()
        SMTooltip:AddLine(L["Tooltip Story Locked"], 1, 1, 1)
        SMTooltip:AddLine(self.lockReason, 1.0, 0.82, 0.35, true)
        SMTooltip:Show()
    end
end)
sTrackBtn:SetScript("OnLeave", function() SMTooltip:Hide() end)

local sCompleteText = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont_Huge"))
sCompleteText:SetTextColor(0.40, 0.82, 0.35)
sCompleteText:SetText(L["Campaign Complete"])

-- Progressive story journal entries (chapter recaps, revealed as quests are completed)
local sJournalHeader = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont_Huge"))
sJournalHeader:SetJustifyH("CENTER")
sJournalHeader:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
sJournalHeader:SetText(L["Journal Header"])

local sJournalSubline = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont"))
sJournalSubline:SetJustifyH("CENTER"); sJournalSubline:SetWordWrap(true)
sJournalSubline:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3])
sJournalSubline:SetText(L["Journal Subline"])

local sJournalEmptyTitle = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont_Huge"))
sJournalEmptyTitle:SetJustifyH("CENTER")
sJournalEmptyTitle:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
sJournalEmptyTitle:SetText(L["Journal Empty Title"])
sJournalEmptyTitle:Hide()

local sJournalEmptyText = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont"))
sJournalEmptyText:SetJustifyH("CENTER"); sJournalEmptyText:SetSpacing(4); sJournalEmptyText:SetWordWrap(true)
sJournalEmptyText:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3])
sJournalEmptyText:SetText(L["Journal Empty Text"])

local sFactionHeader = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont_Large"))
sFactionHeader:SetJustifyH("CENTER")
sFactionHeader:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
sFactionHeader:SetText(L["Section Factions"])
sFactionHeader:Hide()

local sJournalEntries = {}  -- pool of { title = FontString, body = FontString }

function SM.GetJournalEntry(idx)
    if sJournalEntries[idx] then return sJournalEntries[idx] end
    local title = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont_Large"))
    title:SetJustifyH("CENTER")
    title:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
    local body = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont"))
    body:SetJustifyH("LEFT"); body:SetSpacing(4); body:SetWordWrap(true)
    body:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3])
    sJournalEntries[idx] = { title = title, body = body }
    return sJournalEntries[idx]
end

-- SCARLET CRUSADER TAB elements (secret page, see Events.lua kill counter)
local sScarletTitle = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont_Huge"))
sScarletTitle:SetJustifyH("CENTER")
sScarletTitle:SetTextColor(0.90, 0.16, 0.16)
sScarletTitle:SetText(L["Tab Scarlet Crusader"])
sScarletTitle:Hide()

local sScarletCount = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont"))
sScarletCount:SetJustifyH("CENTER")
sScarletCount:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3])
sScarletCount:Hide()

local sScarletCountBtn = CreateFrame("Button", nil, detailChild)
sScarletCountBtn:Hide()
sScarletCountBtn:RegisterForClicks("AnyUp")
sScarletCountBtn:SetScript("OnClick", function()
    if not (IsShiftKeyDown() and SM.InsertScarletLedgerChatLink) then return end
    if not SM.InsertScarletLedgerChatLink() then
        print(L["Addon Debug Prefix"] .. "Ledger share could not open a chat input")
    end
end)
sScarletCountBtn:SetScript("OnEnter", function(self)
    sScarletCount:SetTextColor(1, 1, 1)
    if not SM.Tooltip then return end
    SM.Tooltip:SetOwner(self, "ANCHOR_RIGHT")
    SM.Tooltip:ClearLines()
    SM.Tooltip:AddLine(L["Scarlet Share Hint"], 0.5, 0.5, 0.5)
    SM.Tooltip:Show()
end)
sScarletCountBtn:SetScript("OnLeave", function()
    sScarletCount:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3])
    if SM.Tooltip then SM.Tooltip:Hide() end
end)

-- Scarlet ledger sections mirror the Journal's entry pool: gold chapter-style
-- title above a prose body, created on demand as pages unlock.
local sScarletSections = {}

function SM.GetScarletSection(idx)
    if sScarletSections[idx] then return sScarletSections[idx] end
    local title = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont_Large"))
    title:SetJustifyH("CENTER")
    title:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
    local body = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont"))
    body:SetJustifyH("LEFT"); body:SetSpacing(4); body:SetWordWrap(true)
    body:SetTextColor(C_BODY[1], C_BODY[2], C_BODY[3])
    sScarletSections[idx] = { title = title, body = body }
    return sScarletSections[idx]
end

-- Scarlet hunt list: one centered name per row, struck through once felled.
local sScarletHuntRows = {}

function SM.GetScarletHuntRow(idx)
    if sScarletHuntRows[idx] then return sScarletHuntRows[idx] end
    local text = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont"))
    text:SetJustifyH("CENTER")
    text:SetMaxLines(1); text:SetWordWrap(false)
    local strike = detailChild:CreateTexture(nil, "OVERLAY")
    SM.SetSolidTexture(strike, 0.90, 0.16, 0.16, 0.85)
    strike:SetHeight(1.2)
    sScarletHuntRows[idx] = { text = text, strike = strike }
    return sScarletHuntRows[idx]
end

local storyElements = { sIntro, sTrackBtn, sCompleteText }
local journalElements = { sJournalHeader, sJournalSubline, sJournalEmptyTitle, sJournalEmptyText, sFactionHeader }
local scarletElements = { sScarletTitle, sScarletCount, sScarletCountBtn }

local FactionUI = SM.FactionUI

-- ════════════════════════════════════════════════════════════════════════════
-- PROGRESS TAB elements
-- ════════════════════════════════════════════════════════════════════════════

local dCompleteText = SM.NoShadow(detailChild:CreateFontString(nil, "ARTWORK", "QuestFont_Huge"))
dCompleteText:SetTextColor(0.40, 0.82, 0.35)
dCompleteText:SetText(L["Campaign Complete"])

-- The chapter track, the selected chapter under it and its quest cards
-- (ChapterTrack.lua).
local track = SM.CreateChapterTrack(detailChild, CP, sTrackBtnTemplate)
local progressElements = track.elements

function SM.OpenStoryModeToSelection(storyID, chapterIndex, tab)
    if not storyID then return false end

    StoryModeDB.selectedQuestlineID = storyID
    -- No chapter: the player's current one (ProgressTab.lua).
    StoryModeDB.selectedChapter = chapterIndex
    if tab and SM.SetActiveTab then
        SM.SetActiveTab(tab)
    end

    local attempts = 0
    local function applySelection()
        attempts = attempts + 1
        if not storyFrame:IsShown() and attempts < 5 then
            C_Timer.After(0, applySelection)
            return
        end

        if SM.BuildStoryWindow then SM.BuildStoryWindow() end

        local storyIndex = SM.GetStoryIndexByID and SM.GetStoryIndexByID(storyID) or nil
        if not storyIndex and attempts < 5 then
            C_Timer.After(0, applySelection)
            return
        end
        if not storyIndex then return end

        StoryModeDB.selectedQuestline = storyIndex
        if tab and SM.SetActiveTab then
            SM.SetActiveTab(tab)
        end
        if SM.SelectStory then
            SM.SelectStory(storyIndex, StoryModeDB.selectedChapter)
        end
        detailScroll:SetVerticalScroll(0)

        C_Timer.After(0, function()
            if tab == "progress" then
                SM.SetProgressSelectedChapter(StoryModeDB.selectedChapter or SM.GetProgressSelectedChapter())
                if SM.LayoutSelectedChapter then SM.LayoutSelectedChapter() end
                if SM.CenterTrackOnSelected and track.dTrackClip then
                    SM.CenterTrackOnSelected(track.dTrackClip:GetWidth())
                end
            elseif SM.LayoutDetailTab then
                SM.LayoutDetailTab()
            end
        end)
    end

    if SM.ShowStoryModeFrame then
        SM.ShowStoryModeFrame()
    elseif SM.ToggleStoryModeFrame then
        SM.ToggleStoryModeFrame()
    end

    if storyFrame:IsShown() then
        applySelection()
    else
        -- The first Classic open can need a frame for the panel and scroll
        -- child to exist at their final size before selecting the linked page.
        C_Timer.After(0, applySelection)
    end

    return true
end

SM.DetailUI = {
    detailChild = detailChild,
    detailScroll = detailScroll,
    CP = CP,
    C_BODY = C_BODY,
    C_GOLD = C_GOLD,
    C_DIM = C_DIM,
    RING_GREEN = track.RING_GREEN,
    RING_GOLD = track.RING_GOLD,
    ADVENTURE_COVER_W = ADVENTURE_COVER.width,
    ADVENTURE_COVER_TEX_LEFT = ADVENTURE_COVER.texLeft,
    ADVENTURE_COVER_TEX_RIGHT = ADVENTURE_COVER.texRight,
    ADVENTURE_COVER_TEX_TOP = ADVENTURE_COVER.texTop,
    ADVENTURE_COVER_TEX_BOTTOM = ADVENTURE_COVER.texBottom,
    aCoverFrame = aCoverFrame,
    aCoverTexture = adventureCoverFrame.texture,
    aCoverTitle = adventureCoverFrame.title,
    aCoverDivider = adventureCoverFrame.divider,
    aCoverLevel = adventureCoverFrame.level,
    sIntro = sIntro,
    sTrackBtn = sTrackBtn,
    sTrackBtnSecure = sTrackBtnSecure,
    sCompleteText = sCompleteText,
    sJournalHeader = sJournalHeader,
    sJournalSubline = sJournalSubline,
    sJournalEmptyTitle = sJournalEmptyTitle,
    sJournalEmptyText = sJournalEmptyText,
    sFactionHeader = sFactionHeader,
    sJournalEntries = sJournalEntries,
    sScarletTitle = sScarletTitle,
    sScarletCount = sScarletCount,
    sScarletCountBtn = sScarletCountBtn,
    sScarletSections = sScarletSections,
    sScarletHuntRows = sScarletHuntRows,
    dTitle = dTitle,
    dProgSummary = track.dProgSummary,
    dTrackContainer = track.dTrackContainer,
    dTrackClip = track.dTrackClip,
    dTrackInner = track.dTrackInner,
    dTrackNodes = track.dTrackNodes,
    dTrackArrows = track.dTrackArrows,
    dTrackLeftBtn = track.dTrackLeftBtn,
    dTrackRightBtn = track.dTrackRightBtn,
    dChapterTitle = track.dChapterTitle,
    dChapterSummary = track.dChapterSummary,
    dChapterNote = track.dChapterNote,
    dChapterAchievement = track.dChapterAchievement,
    dChapterAchievementCard = track.dChapterAchievementCard,
    dMarkViewedBtn = track.dMarkViewedBtn,
    dQuestCards = track.dQuestCards,
    TRACK_NODE_SIZE = track.TRACK_NODE_SIZE,
    TRACK_ARROW_GAP = track.TRACK_ARROW_GAP,
    TRACK_STEP = track.TRACK_STEP,
    TRACK_H = track.TRACK_H,
    QCARD_GAP = track.QCARD_GAP,
}

function SM.ShowDetail(show)
    -- Always hide both frames here. When opening a new story, the hero icon
    -- and adventure cover both still hold the previous story's content, and
    -- ShowTab (which runs from the deferred LayoutDetailTab) is what reveals
    -- the correct frame once the new texture/title have been assigned. Showing
    -- heroFrame eagerly here caused a 1–2 frame flicker of the old content.
    heroFrame:Hide()
    aCoverFrame:Hide()
end

function SM.ShowTab(tab)
    -- Each tab sets the page's height; the Story tab fits it to its button.
    SM.FitDetailPageTo(nil)
    -- Hide all tab-specific elements
    for _, el in ipairs(storyElements) do el:Hide() end
    for _, el in ipairs(journalElements) do el:Hide() end
    for _, entry in ipairs(sJournalEntries) do entry.title:Hide(); entry.body:Hide(); if entry.voice then entry.voice:Hide() end end
    for _, el in ipairs(progressElements) do el:Hide() end
    for _, el in ipairs(scarletElements) do el:Hide() end
    for _, entry in ipairs(sScarletSections) do entry.title:Hide(); entry.body:Hide() end
    for _, row in ipairs(sScarletHuntRows) do row.text:Hide(); row.strike:Hide() end
    SM.HideChapterTrack()
    sTrackBtn:Hide(); sCompleteText:Hide()
    dCompleteText:Hide()
    aCoverFrame:Hide()
    FactionUI:HideAll()
    heroFrame:Hide()
    heroPort:Show()
    heroFrame:SetHeight(HERO_ICON + 60)
    dTitle:ClearAllPoints()
    dTitle:SetPoint("TOP", heroPort, "BOTTOM", 0, -12)
    if tab ~= "story" then
        SM.SetSecureOverlayActive(false)
    end

    if tab == "story" then
        heroFrame:Hide()
        aCoverFrame:Show()
        for _, el in ipairs(storyElements) do el:Show() end
    elseif tab == "journal" then
        for _, el in ipairs(journalElements) do el:Show() end
    elseif tab == "scarlet" then
        for _, el in ipairs(scarletElements) do el:Show() end
    elseif tab == "progress" then
        heroPort:Hide()
        heroFrame:SetHeight(50)
        dTitle:ClearAllPoints()
        dTitle:SetPoint("TOP", heroFrame, "TOP", 0, -18)
        heroFrame:Show()
        for _, el in ipairs(progressElements) do el:Show() end
    end
end

function SM.SetActiveTab(tab)
    activeTab = tab
    if SM.ForeverWindow then SM.ForeverWindow.SetDetailTab(tab) end
    tabStoryLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
    tabProgressLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
    tabJournalLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
    tabScarletLabel:SetTextColor(C_SCARLET[1], C_SCARLET[2], C_SCARLET[3])
    if tab == "story" then
        tabStoryLabel:SetTextColor(1, 1, 1)
    elseif tab == "journal" then
        tabJournalLabel:SetTextColor(1, 1, 1)
    elseif tab == "scarlet" then
        tabScarletLabel:SetTextColor(1, 1, 1)
    else
        tabProgressLabel:SetTextColor(1, 1, 1)
    end
end

SM.ShowDetail(false)
function SM.HideInitialDetailElements()
    for _, el in ipairs(storyElements) do el:Hide() end
    for _, el in ipairs(journalElements) do el:Hide() end
    for _, el in ipairs(progressElements) do el:Hide() end
    for _, el in ipairs(scarletElements) do el:Hide() end
end

SM.HideInitialDetailElements()

-- ════════════════════════════════════════════════════════════════════════════
-- UpdateStoryDetail  +  LayoutDetailTab
-- ════════════════════════════════════════════════════════════════════════════

-- ── Layout the currently active tab ─────────────────────────────────────────
-- The per-tab branches each live in their own local function so that the
-- dispatcher does not exceed Lua's 60-upvalue limit.

function SM.LayoutDetailTab()
    local data = currentStoryData
    if not data then return end

    local w = detailChild:GetWidth()
    local contentW = w - CP * 2
    local visibleContentW = w - 34

    SM.ShowTab(activeTab)
    if SM.UpdateLeftPanelForTab then
        SM.UpdateLeftPanelForTab(activeTab, data)
    end

    local divW = w - DP * 2
    if divW < 20 then divW = 400 end

    if activeTab == "story" then
        SM.LayoutStoryTab(data, w, contentW, visibleContentW)
    elseif activeTab == "journal" then
        SM.LayoutJournalTab(data, w, contentW, visibleContentW)
    elseif activeTab == "scarlet" then
        SM.LayoutScarletTab(data, w, contentW, visibleContentW)
    elseif activeTab == "progress" then
        SM.LayoutProgressTab(data, w, contentW, visibleContentW)
    end
end

-- ── Tab hover + click handlers ──────────────────────────────────────────────
-- silent: the caller already played the tab sound (the Forever side tabs do).
function SM.SelectDetailTab(tab, silent)
    if activeTab == tab or not currentStoryData then return end
    if not silent then PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB) end
    SM.SetActiveTab(tab)
    detailScroll:SetVerticalScroll(0)
    SM.LayoutDetailTab()
end

if skinLayout then
    SM.ForeverWindow.AddDetailTabs(storyFrame, function(tab) SM.SelectDetailTab(tab, true) end)
end

tabStoryHit:SetScript("OnEnter", function()
    if activeTab ~= "story" then tabStoryLabel:SetTextColor(1, 1, 1) end
end)
tabStoryHit:SetScript("OnLeave", function()
    if activeTab ~= "story" then tabStoryLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3]) end
end)
tabStoryHit:SetScript("OnClick", function() SM.SelectDetailTab("story") end)

tabProgressHit:SetScript("OnEnter", function()
    if activeTab ~= "progress" then tabProgressLabel:SetTextColor(1, 1, 1) end
end)
tabProgressHit:SetScript("OnLeave", function()
    if activeTab ~= "progress" then tabProgressLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3]) end
end)
tabProgressHit:SetScript("OnClick", function() SM.SelectDetailTab("progress") end)

tabJournalHit:SetScript("OnEnter", function()
    if activeTab ~= "journal" then tabJournalLabel:SetTextColor(1, 1, 1) end
end)
tabJournalHit:SetScript("OnLeave", function()
    if activeTab ~= "journal" then tabJournalLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3]) end
end)
tabJournalHit:SetScript("OnClick", function() SM.SelectDetailTab("journal") end)

tabScarletHit:SetScript("OnEnter", function()
    if activeTab ~= "scarlet" then tabScarletLabel:SetTextColor(1, 1, 1) end
end)
tabScarletHit:SetScript("OnLeave", function()
    if activeTab ~= "scarlet" then tabScarletLabel:SetTextColor(C_SCARLET[1], C_SCARLET[2], C_SCARLET[3]) end
end)
tabScarletHit:SetScript("OnClick", function() SM.SelectDetailTab("scarlet") end)

-- ── Main entry point ────────────────────────────────────────────────────────
function SM.UpdateStoryDetail(data)
    -- Another story, or the start page, opens at its top. Kept where the
    -- last page was scrolled to, it started there and crept up as its page
    -- was measured again (SM.FitDetailPageTo) and came out shorter.
    if data ~= currentStoryData then detailScroll:SetVerticalScroll(0) end
    if not data then
        currentStoryData = nil
        SM.ShowDetail(false)
        -- Hide all tab elements
        for _, el in ipairs(storyElements) do el:Hide() end
        for _, el in ipairs(journalElements) do el:Hide() end
        for _, entry in ipairs(sJournalEntries) do entry.title:Hide(); entry.body:Hide(); if entry.voice then entry.voice:Hide() end end
        for _, el in ipairs(progressElements) do el:Hide() end
        for _, el in ipairs(scarletElements) do el:Hide() end
        for _, entry in ipairs(sScarletSections) do entry.title:Hide(); entry.body:Hide() end
        for _, row in ipairs(sScarletHuntRows) do row.text:Hide(); row.strike:Hide() end
        SM.HideChapterTrack()
        sTrackBtn:Hide(); sCompleteText:Hide()
        SM.SetSecureOverlayActive(false)
        dCompleteText:Hide()
        introText:SetText(SM.ShowFinishedIntro() and L["Intro Text Complete"] or L["Intro Text"])
        SetIntroVisible(true)
        heroIcon:SetTexture(nil)
        smHeaderSub:SetText("")
        SM.SetActiveTab("story")
        -- Hide tabs on intro page
        tabStoryLabel:Hide(); tabProgressLabel:Hide(); tabJournalLabel:Hide()
        tabStoryHit:Hide(); tabProgressHit:Hide(); tabJournalHit:Hide()
        tabScarletLabel:Hide(); tabScarletHit:Hide()
        if SM.ForeverWindow then SM.ForeverWindow.ShowStory(nil) end
        LayoutIntro()
        C_Timer.After(0, function()
            local w = detailScroll:GetWidth()
            if w > 20 then
                detailChild:SetWidth(w)
            end
            C_Timer.After(0, function()
                LayoutIntro()
            end)
        end)
        return
    end

    currentStoryData = data
    SetIntroVisible(false); SM.ShowDetail(true)
    tabStoryLabel:Show(); tabProgressLabel:Show(); tabJournalLabel:Show()
    tabStoryHit:Show(); tabProgressHit:Show(); tabJournalHit:Show()

    local showScarletTab = data.secretTab == true
        and SM.IsScarletCrusaderRevealed and SM.IsScarletCrusaderRevealed()
    tabScarletLabel:SetShown(showScarletTab)
    tabScarletHit:SetShown(showScarletTab)
    if activeTab == "scarlet" and not showScarletTab then
        SM.SetActiveTab("story")
    end
    if SM.ForeverWindow then SM.ForeverWindow.ShowStory(data, showScarletTab) end

    -- Portrait icon (creature portrait or texture)
    heroIcon:SetTexture(nil)
    if data.portraitDisplayID then
        heroIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        SetPortraitTextureFromCreatureDisplayID(heroIcon, data.portraitDisplayID)
        if not heroIcon:GetTexture() then
            local fallback = data.race and HERITAGE_ICON_BY_RACE[data.race]
            heroIcon:SetTexCoord(0.16, 0.84, 0.12, 0.88)
            if not (fallback and SM.SafeSetTexture(heroIcon, fallback)) then
                SM.SafeSetTexture(heroIcon, HERITAGE_ICON_FALLBACK)
            end
        end
    else
        local iconID
        if data.achievementID then
            local _,_,_,_,_,_,_,_,_,achIcon = GetAchievementInfo(data.achievementID)
            if achIcon and achIcon ~= 0 then iconID = achIcon end
        end
        iconID = data.icon or iconID
        if iconID and iconID ~= 0 then
            heroIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            if not SM.SafeSetTexture(heroIcon, iconID) then
                local fallback = data.race and HERITAGE_ICON_BY_RACE[data.race]
                heroIcon:SetTexCoord(0.16, 0.84, 0.12, 0.88)
                if not (fallback and SM.SafeSetTexture(heroIcon, fallback)) then
                    SM.SafeSetTexture(heroIcon, HERITAGE_ICON_FALLBACK)
                end
            end
        else
            local fallback = data.race and HERITAGE_ICON_BY_RACE[data.race]
            heroIcon:SetTexCoord(0.16, 0.84, 0.12, 0.88)
            if not (fallback and SM.SafeSetTexture(heroIcon, fallback)) then
                SM.SafeSetTexture(heroIcon, HERITAGE_ICON_FALLBACK)
            end
        end
    end

    local displayTitle = data.title
    if (not displayTitle or displayTitle == "") and data.achievementID then
        local _, achName = GetAchievementInfo(data.achievementID)
        if achName then displayTitle = achName end
    end

    smHeaderSub:SetText("")
    dTitle:SetText(displayTitle)
    SM.ApplyAdventureCoverFrame(adventureCoverFrame, data, displayTitle)
    sIntro:SetText(SM.GetStoryIntroText(data))

    -- Layout the active tab
    SM.ScheduleLayout(function()
        local w = detailChild:GetWidth()
        if w > 20 then sIntro:SetWidth(w - CP * 2) end
        SM.LayoutDetailTab()
    end)
end

-- ════════════════════════════════════════════════════════════════════════════
-- Left panel: category dividers + card building
-- ════════════════════════════════════════════════════════════════════════════

function SM.RefreshCurrentStoryDetail(data)
    if storyFrame:IsShown() and currentStoryData and (not data or currentStoryData == data) then
        SM.UpdateStoryDetail(currentStoryData)
    end
end

storyFrame:SetScript("OnShow", function()
    PlaySound(SOUNDKIT.IG_MAINMENU_OPEN)
    SM.BuildStoryWindow()
    SM.GamepadFrameShown(storyFrame)
    -- Frame 1: let layout settle so detailScroll has a real width
    C_Timer.After(0, function()
        local w = detailScroll:GetWidth()
        if w > 20 then detailChild:SetWidth(w) end
        -- Frame 2: now word-wrap can measure properly
        C_Timer.After(0, function()
            -- Restore last selected questline, or default to intro
            local savedID = StoryModeDB.selectedQuestlineID
            local savedIdx = StoryModeDB.selectedQuestline or 0
            if savedID then
                savedIdx = SM.GetStoryIndexByID(savedID) or savedIdx
            end
            -- Validate saved index exists
            if savedIdx > 0 and SM.GetStoryDataByIndex(savedIdx) then
                SM.SelectStory(savedIdx, StoryModeDB.selectedChapter)
            else
                SM.SelectStory(0)  -- default to Introduction card
            end
        end)
    end)
end)

storyFrame:SetScript("OnHide", function()
    PlaySound(SOUNDKIT.IG_MAINMENU_CLOSE)
    -- A chapter picked on the track lasts while the window is open; opened
    -- again, the story shows the player's current chapter.
    StoryModeDB.selectedChapter = nil
    SM.GamepadFrameHidden(storyFrame)
end)


function SM.ToggleStoryModeFrame()
    if InCombatLockdown() then
        UIErrorsFrame:AddMessage(L["Error In Combat"], 1, 0.1, 0.1)
        return
    end

    C_Timer.After(0, function()
        if storyFrame:IsShown() then
            storyFrame:Hide()
        else
            storyFrame:Show()
        end
    end)
end

function SM.ShowStoryModeFrame()
    if InCombatLockdown() then
        UIErrorsFrame:AddMessage(L["Error In Combat"], 1, 0.1, 0.1)
        return
    end

    C_Timer.After(0, function()
        if not storyFrame:IsShown() then
            storyFrame:Show()
        end
    end)
end

-- The game's Key Bindings settings list Story Mode in its own section, with
-- one key to open or close the window (Bindings.xml).
BINDING_HEADER_STORYMODE = L["Addon Name"]
BINDING_NAME_STORYMODE_TOGGLE = L["Binding Toggle Story Mode"]

function StoryMode_ToggleFrame()
    SM.ToggleStoryModeFrame()
end

function StoryMode_AddonCompartment_OnClick(_, button)
    if button and button ~= "LeftButton" then return end
    SM.ToggleStoryModeFrame()
end

function StoryMode_AddonCompartment_OnEnter(nameOrButton, maybeButton)
    local menuButton = maybeButton or nameOrButton
    if not menuButton or not menuButton.GetObjectType then return end

    SMTooltip:SetOwner(menuButton, "ANCHOR_LEFT")
    SMTooltip:ClearLines()
    SMTooltip:AddLine(L["Minimap Tooltip Title"])
    SMTooltip:AddLine(L["Minimap Tooltip Open"])
    SMTooltip._minW = 0
    SMTooltip:Show()
end

function StoryMode_AddonCompartment_OnLeave()
    SMTooltip:Hide()
end

SM.MinimapButton_Init = SM.CreateMinimapButton(storyFrame, SMTooltip, C_BODY)
SM.ShowStoryBanner, SM.ShowStoryComplete = SM.CreateBanners()
SM.InitializeSlashCommands()
SM.InitializeCoreEvents(storyFrame)
if skinLayout then SM.ForeverWindow.Attach(storyFrame) end
