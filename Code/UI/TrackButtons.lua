local _, SM = ...
local L = SM.L

-- The buttons that track a quest: what a click does, and how it opens the
-- world map on the quest.

-- ── Map buttons ─────────────────────────────────────────────────────────
-- Where Story Mode may not open the world map itself (SM.MapIsRestricted),
-- a quest card, its Track Quest button and the Story tab's Begin or
-- Continue Story button (StoryTrackButton.lua) are the game's action buttons
-- (InsecureActionButtonTemplate), which out of combat act in Blizzard's own
-- code. Their click script runs first, as PreClick, and tracks the quest;
-- with the map's Quest Objectives filter on it then gives the button its
-- action. A quest in the log clicks its line in the objective tracker
-- (SM.GetTrackerQuestButton), and the game opens the map on it as that click
-- does, with its objectives. Any other quest runs the game's /mappin
-- command for its spot (SM.GetMapPinMacro), and the game opens the map
-- there, marked and pinged. The window closes after that, in PostClick.
local MAP_BUTTON_TEMPLATE = "InsecureActionButtonTemplate"

-- action: "click" (value: the button to click), "macro" (value: its text)
-- or nil for none.
local function SetMapAction(button, action, value)
    button:SetAttribute("type", action)
    button:SetAttribute("macrotext", action == "macro" and value or nil)
    button:SetAttribute("clickbutton", action == "click" and value or nil)
end

local function CloseStoryWindow()
    local storyFrame = SM.GetStoryModeFrame and SM.GetStoryModeFrame()
    if storyFrame then storyFrame:Hide() end
end

-- The template list for a button that may open the map, and whether it can.
local function MapButtonTemplate(template)
    if not (SM.MapIsRestricted and SM.MapIsRestricted()) then return template, false end
    if not (C_XMLUtil and C_XMLUtil.GetTemplateInfo and C_XMLUtil.GetTemplateInfo(MAP_BUTTON_TEMPLATE)) then
        return template, false
    end
    return template and (template .. "," .. MAP_BUTTON_TEMPLATE) or MAP_BUTTON_TEMPLATE, true
end

local function SetUpMapButton(button)
    button.opensMap = true
    -- Act on the mouse button's release, like a plain button, not on its
    -- press as the game's ActionButtonUseKeyDown option has action buttons do.
    button:SetAttribute("useOnKeyDown", false)
    button:SetScript("PostClick", function(self)
        if not self:GetAttribute("type") then return end
        SetMapAction(self, nil)
        CloseStoryWindow()
    end)
end

-- A button's click handler: PreClick on a map button, so the game's own
-- OnClick runs the macro after it.
local function SetClickScript(button, handler)
    button:SetScript(button.opensMap and "PreClick" or "OnClick", handler)
end

-- For the quest cards (QuestCard.lua, LegacyQuestCard.lua) and the Story tab's
-- button (StoryTrackButton.lua, StoryTab.lua).
SM.MapButtonTemplate, SM.SetUpMapButton, SM.SetMapClickScript = MapButtonTemplate, SetUpMapButton, SetClickScript

-- Tracks a quest and closes the window. button: the card, Track Quest or
-- Story tab button clicked. A map button opens the map on the quest after this (see
-- Map buttons), and the window closes then.
function SM.ExecuteTrackButton(data, quest, button)
    if not data or not quest then return end
    local result = SM.SetWaypointForQuest(data, quest)
    SM.PrintTrackResult(result, quest, data)
    if button and button.opensMap then
        local trackerButton = SM.GetTrackerQuestButton(result)
        if trackerButton then
            SetMapAction(button, "click", trackerButton)
            return
        end
        local macro = SM.GetMapPinMacro(result)
        if macro then
            SetMapAction(button, "macro", macro)
            if result.kind == "supertracked" then SM.ClearMapPinAfterMap(result) end
            return
        end
    end
    CloseStoryWindow()
end

-- WoW Forever hides Lua errors unless scriptErrors is on, so a button that
-- fails there just seems to do nothing. There its errors go to chat too.
function SM.RunTrackButton(data, quest, button)
    if not SM.Client.isForever then
        SM.ExecuteTrackButton(data, quest, button)
        return
    end
    local ok, err = pcall(SM.ExecuteTrackButton, data, quest, button)
    if not ok then
        print(L["Addon Prefix"] .. tostring(err))
        geterrorhandler()(err)
    end
end
