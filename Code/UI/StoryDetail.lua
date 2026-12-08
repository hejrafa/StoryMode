local _, SM = ...
local L = SM.L
local C_GOLD = SM.UIColors.gold
local HERITAGE_ICON_BY_RACE = SM.HeritageIconByRace
local HERITAGE_ICON_FALLBACK = SM.HeritageIconFallback

-- The window's detail side: which story it shows, which tab is open, and what
-- each tab shows and hides. StoryMode.lua makes the frames and hands them on
-- through SM.DetailUI.

-- Exposed for Code/Core/Progress.lua so lore/replayable chapter progress can read
-- the selected story without coupling that module to the UI implementation.
local currentStoryData = nil  -- assigned by UpdateStoryDetail
function SM.GetCurrentStoryData()
    return currentStoryData
end
function SM.SetCurrentStoryData(data)
    currentStoryData = data
end

local activeTab = "story"

function SM.ShowDetail(show)
    local ui = SM.DetailUI
    -- Always hide both frames here. When opening a new story, the hero icon
    -- and adventure cover both still hold the previous story's content, and
    -- ShowTab (which runs from the deferred LayoutDetailTab) is what reveals
    -- the correct frame once the new texture/title have been assigned. Showing
    -- heroFrame eagerly here caused a 1–2 frame flicker of the old content.
    ui.heroFrame:Hide()
    ui.aCoverFrame:Hide()
end

function SM.ShowTab(tab)
    local ui = SM.DetailUI
    -- Each tab sets the page's height; the Story tab fits it to its button.
    SM.FitDetailPageTo(nil)
    -- Hide all tab-specific elements
    for _, el in ipairs(ui.storyElements) do el:Hide() end
    for _, el in ipairs(ui.journalElements) do el:Hide() end
    for _, entry in ipairs(ui.sJournalEntries) do entry.title:Hide(); entry.body:Hide(); if entry.voice then entry.voice:Hide() end end
    for _, el in ipairs(ui.progressElements) do el:Hide() end
    for _, el in ipairs(ui.scarletElements) do el:Hide() end
    for _, entry in ipairs(ui.sScarletSections) do entry.title:Hide(); entry.body:Hide() end
    for _, row in ipairs(ui.sScarletHuntRows) do row.text:Hide(); row.strike:Hide() end
    SM.HideChapterTrack()
    ui.sTrackBtn:Hide(); ui.sCompleteText:Hide()
    ui.dCompleteText:Hide()
    ui.aCoverFrame:Hide()
    SM.FactionUI:HideAll()
    ui.heroFrame:Hide()
    ui.heroPort:Show()
    ui.heroFrame:SetHeight(ui.HERO_ICON + 60)
    ui.dTitle:ClearAllPoints()
    ui.dTitle:SetPoint("TOP", ui.heroPort, "BOTTOM", 0, -12)
    if tab ~= "story" then
        SM.SetSecureOverlayActive(false)
    end

    if tab == "story" then
        ui.heroFrame:Hide()
        ui.aCoverFrame:Show()
        for _, el in ipairs(ui.storyElements) do el:Show() end
    elseif tab == "journal" then
        for _, el in ipairs(ui.journalElements) do el:Show() end
    elseif tab == "scarlet" then
        for _, el in ipairs(ui.scarletElements) do el:Show() end
    elseif tab == "progress" then
        ui.heroPort:Hide()
        ui.heroFrame:SetHeight(50)
        ui.dTitle:ClearAllPoints()
        ui.dTitle:SetPoint("TOP", ui.heroFrame, "TOP", 0, -18)
        ui.heroFrame:Show()
        for _, el in ipairs(ui.progressElements) do el:Show() end
    end
end

function SM.SetActiveTab(tab)
    local ui = SM.DetailUI
    activeTab = tab
    if SM.ForeverWindow then SM.ForeverWindow.SetDetailTab(tab) end
    ui.tabStoryLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
    ui.tabProgressLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
    ui.tabJournalLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3])
    ui.tabScarletLabel:SetTextColor(ui.C_SCARLET[1], ui.C_SCARLET[2], ui.C_SCARLET[3])
    if tab == "story" then
        ui.tabStoryLabel:SetTextColor(1, 1, 1)
    elseif tab == "journal" then
        ui.tabJournalLabel:SetTextColor(1, 1, 1)
    elseif tab == "scarlet" then
        ui.tabScarletLabel:SetTextColor(1, 1, 1)
    else
        ui.tabProgressLabel:SetTextColor(1, 1, 1)
    end
end

function SM.HideInitialDetailElements()
    local ui = SM.DetailUI
    for _, el in ipairs(ui.storyElements) do el:Hide() end
    for _, el in ipairs(ui.journalElements) do el:Hide() end
    for _, el in ipairs(ui.progressElements) do el:Hide() end
    for _, el in ipairs(ui.scarletElements) do el:Hide() end
end

-- ── Layout the currently active tab ─────────────────────────────────────────
-- Each tab's own layout is in its file (StoryTab.lua, ProgressTab.lua,
-- JournalTab.lua, ScarletTab.lua).
function SM.LayoutDetailTab()
    local ui = SM.DetailUI
    local data = currentStoryData
    if not data then return end

    local w = ui.detailChild:GetWidth()
    local contentW = w - ui.CP * 2
    local visibleContentW = w - 34

    SM.ShowTab(activeTab)
    if SM.UpdateLeftPanelForTab then
        SM.UpdateLeftPanelForTab(activeTab, data)
    end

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

-- silent: the caller already played the tab sound (the Forever side tabs do).
function SM.SelectDetailTab(tab, silent)
    local ui = SM.DetailUI
    if activeTab == tab or not currentStoryData then return end
    if not silent then PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB) end
    SM.SetActiveTab(tab)
    ui.detailScroll:SetVerticalScroll(0)
    SM.LayoutDetailTab()
end

-- ── Tab hover + click handlers ──────────────────────────────────────────────
function SM.SetUpDetailTabs()
    local ui = SM.DetailUI
    ui.tabStoryHit:SetScript("OnEnter", function()
        if activeTab ~= "story" then ui.tabStoryLabel:SetTextColor(1, 1, 1) end
    end)
    ui.tabStoryHit:SetScript("OnLeave", function()
        if activeTab ~= "story" then ui.tabStoryLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3]) end
    end)
    ui.tabStoryHit:SetScript("OnClick", function() SM.SelectDetailTab("story") end)

    ui.tabProgressHit:SetScript("OnEnter", function()
        if activeTab ~= "progress" then ui.tabProgressLabel:SetTextColor(1, 1, 1) end
    end)
    ui.tabProgressHit:SetScript("OnLeave", function()
        if activeTab ~= "progress" then ui.tabProgressLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3]) end
    end)
    ui.tabProgressHit:SetScript("OnClick", function() SM.SelectDetailTab("progress") end)

    ui.tabJournalHit:SetScript("OnEnter", function()
        if activeTab ~= "journal" then ui.tabJournalLabel:SetTextColor(1, 1, 1) end
    end)
    ui.tabJournalHit:SetScript("OnLeave", function()
        if activeTab ~= "journal" then ui.tabJournalLabel:SetTextColor(C_GOLD[1], C_GOLD[2], C_GOLD[3]) end
    end)
    ui.tabJournalHit:SetScript("OnClick", function() SM.SelectDetailTab("journal") end)

    ui.tabScarletHit:SetScript("OnEnter", function()
        if activeTab ~= "scarlet" then ui.tabScarletLabel:SetTextColor(1, 1, 1) end
    end)
    ui.tabScarletHit:SetScript("OnLeave", function()
        if activeTab ~= "scarlet" then ui.tabScarletLabel:SetTextColor(ui.C_SCARLET[1], ui.C_SCARLET[2], ui.C_SCARLET[3]) end
    end)
    ui.tabScarletHit:SetScript("OnClick", function() SM.SelectDetailTab("scarlet") end)
end

-- ── Main entry point ────────────────────────────────────────────────────────
function SM.UpdateStoryDetail(data)
    local ui = SM.DetailUI
    -- Another story, or the start page, opens at its top. Kept where the
    -- last page was scrolled to, it started there and crept up as its page
    -- was measured again (SM.FitDetailPageTo) and came out shorter.
    if data ~= currentStoryData then ui.detailScroll:SetVerticalScroll(0) end
    if not data then
        currentStoryData = nil
        SM.ShowDetail(false)
        -- Hide all tab elements
        for _, el in ipairs(ui.storyElements) do el:Hide() end
        for _, el in ipairs(ui.journalElements) do el:Hide() end
        for _, entry in ipairs(ui.sJournalEntries) do entry.title:Hide(); entry.body:Hide(); if entry.voice then entry.voice:Hide() end end
        for _, el in ipairs(ui.progressElements) do el:Hide() end
        for _, el in ipairs(ui.scarletElements) do el:Hide() end
        for _, entry in ipairs(ui.sScarletSections) do entry.title:Hide(); entry.body:Hide() end
        for _, row in ipairs(ui.sScarletHuntRows) do row.text:Hide(); row.strike:Hide() end
        SM.HideChapterTrack()
        ui.sTrackBtn:Hide(); ui.sCompleteText:Hide()
        SM.SetSecureOverlayActive(false)
        ui.dCompleteText:Hide()
        ui.introText:SetText(SM.ShowFinishedIntro() and L["Intro Text Complete"] or L["Intro Text"])
        ui.SetIntroVisible(true)
        ui.heroIcon:SetTexture(nil)
        ui.smHeaderSub:SetText("")
        SM.SetActiveTab("story")
        -- Hide tabs on intro page
        ui.tabStoryLabel:Hide(); ui.tabProgressLabel:Hide(); ui.tabJournalLabel:Hide()
        ui.tabStoryHit:Hide(); ui.tabProgressHit:Hide(); ui.tabJournalHit:Hide()
        ui.tabScarletLabel:Hide(); ui.tabScarletHit:Hide()
        if SM.ForeverWindow then SM.ForeverWindow.ShowStory(nil) end
        ui.LayoutIntro()
        C_Timer.After(0, function()
            local w = ui.detailScroll:GetWidth()
            if w > 20 then
                ui.detailChild:SetWidth(w)
            end
            C_Timer.After(0, function()
                ui.LayoutIntro()
            end)
        end)
        return
    end

    currentStoryData = data
    ui.SetIntroVisible(false); SM.ShowDetail(true)
    ui.tabStoryLabel:Show(); ui.tabProgressLabel:Show(); ui.tabJournalLabel:Show()
    ui.tabStoryHit:Show(); ui.tabProgressHit:Show(); ui.tabJournalHit:Show()

    local showScarletTab = data.secretTab == true
        and SM.IsScarletCrusaderRevealed and SM.IsScarletCrusaderRevealed()
    ui.tabScarletLabel:SetShown(showScarletTab)
    ui.tabScarletHit:SetShown(showScarletTab)
    if activeTab == "scarlet" and not showScarletTab then
        SM.SetActiveTab("story")
    end
    if SM.ForeverWindow then SM.ForeverWindow.ShowStory(data, showScarletTab) end

    -- Portrait icon (creature portrait or texture)
    ui.heroIcon:SetTexture(nil)
    if data.portraitDisplayID then
        ui.heroIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        SetPortraitTextureFromCreatureDisplayID(ui.heroIcon, data.portraitDisplayID)
        if not ui.heroIcon:GetTexture() then
            local fallback = data.race and HERITAGE_ICON_BY_RACE[data.race]
            ui.heroIcon:SetTexCoord(0.16, 0.84, 0.12, 0.88)
            if not (fallback and SM.SafeSetTexture(ui.heroIcon, fallback)) then
                SM.SafeSetTexture(ui.heroIcon, HERITAGE_ICON_FALLBACK)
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
            ui.heroIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            if not SM.SafeSetTexture(ui.heroIcon, iconID) then
                local fallback = data.race and HERITAGE_ICON_BY_RACE[data.race]
                ui.heroIcon:SetTexCoord(0.16, 0.84, 0.12, 0.88)
                if not (fallback and SM.SafeSetTexture(ui.heroIcon, fallback)) then
                    SM.SafeSetTexture(ui.heroIcon, HERITAGE_ICON_FALLBACK)
                end
            end
        else
            local fallback = data.race and HERITAGE_ICON_BY_RACE[data.race]
            ui.heroIcon:SetTexCoord(0.16, 0.84, 0.12, 0.88)
            if not (fallback and SM.SafeSetTexture(ui.heroIcon, fallback)) then
                SM.SafeSetTexture(ui.heroIcon, HERITAGE_ICON_FALLBACK)
            end
        end
    end

    local displayTitle = data.title
    if (not displayTitle or displayTitle == "") and data.achievementID then
        local _, achName = GetAchievementInfo(data.achievementID)
        if achName then displayTitle = achName end
    end

    ui.smHeaderSub:SetText("")
    ui.dTitle:SetText(displayTitle)
    SM.ApplyAdventureCoverFrame(ui.adventureCoverFrame, data, displayTitle)
    ui.sIntro:SetText(SM.GetStoryIntroText(data))

    -- Layout the active tab
    SM.ScheduleLayout(function()
        local w = ui.detailChild:GetWidth()
        if w > 20 then ui.sIntro:SetWidth(w - ui.CP * 2) end
        SM.LayoutDetailTab()
    end)
end

function SM.RefreshCurrentStoryDetail(data)
    if SM.GetStoryModeFrame():IsShown() and currentStoryData and (not data or currentStoryData == data) then
        SM.UpdateStoryDetail(currentStoryData)
    end
end
