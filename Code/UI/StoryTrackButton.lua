local _, SM = ...
local L = SM.L
local SMTooltip = SM.Tooltip

-- CTA button on story tab (big red Trading Post style)
-- The visible button is a standard Button so it can anchor freely to
-- FontStrings during layout. An invisible action button (sTrackBtnSecure)
-- sits on top of it; that overlay is what receives the click and runs the
-- tracking calls (OpenWorldMap / AddQuestWatch / SetSuperTracked* /
-- SetUserWaypoint) through its macro, away from Blizzard's quest-reward
-- money-frame path.
-- Where the world map is restricted, the button itself is also an action
-- button that opens the map on the quest it tracks, as quest cards do
-- (Map buttons, TrackButtons.lua); the overlay, where it's used, sits on top.
local detailChild, sTrackBtn, sTrackBtnSecure  -- set by SM.CreateStoryTrackButton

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

-- Makes both buttons, once, on the detail page (StoryMode.lua). Also returns
-- the visible button's template, which the chapter track's button uses too.
function SM.CreateStoryTrackButton(parent)
    detailChild = parent

    local sTrackBtnTemplate = C_XMLUtil and C_XMLUtil.GetTemplateInfo
        and C_XMLUtil.GetTemplateInfo("SharedButtonLargeTemplate")
        and "SharedButtonLargeTemplate" or "UIPanelButtonTemplate"
    local sTrackBtnMapTemplate, sTrackBtnOpensMap = SM.MapButtonTemplate(sTrackBtnTemplate)
    sTrackBtn = CreateFrame("Button", nil, detailChild, sTrackBtnMapTemplate)
    if sTrackBtnOpensMap then SM.SetUpMapButton(sTrackBtn) end
    sTrackBtn:SetSize(240, 40)
    sTrackBtn:SetText(L["Button Begin Story"])
    sTrackBtn:RegisterForClicks("AnyUp")
    sTrackBtn.lockReason = nil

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
    sTrackBtnSecure = CreateFrame("Button", "StoryModeTrackButton", detailChild, "InsecureActionButtonTemplate")
    sTrackBtnSecure:SetSize(240, 40)
    sTrackBtnSecure:SetPoint("TOPLEFT", detailChild, "TOPLEFT", 0, 0)
    sTrackBtnSecure:RegisterForClicks("AnyUp")
    sTrackBtnSecure:SetAttribute("type", "macro")
    sTrackBtnSecure:SetAttribute("macrotext", "/run StoryMode_ExecuteSecureTrack()")
    sTrackBtnSecure:SetFrameLevel((sTrackBtn:GetFrameLevel() or 0) + 5)
    sTrackBtnSecure:Hide()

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

    return sTrackBtn, sTrackBtnSecure, sTrackBtnTemplate
end
