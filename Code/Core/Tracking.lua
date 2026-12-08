local addonName, SM = ...
local L = SM.L

local function EnsureTrivialQuestsVisible()
    for i = 1, SM.GetNumTrackingTypes() do
        local info = SM.GetTrackingInfo(i)
        if info and not info.active then
            local isTrivial = (MINIMAP_TRACKING_TRIVIAL_QUESTS and info.name == MINIMAP_TRACKING_TRIVIAL_QUESTS)
                or info.name == "Trivial Quests"
                or info.name == "Low Level Quests"
            if isTrivial then
                local idx, name = i, info.name
                C_Timer.After(0, function()
                    SM.SetTracking(idx, true)
                    print(L["Addon Prefix"] .. string.format(L["Tracking Enabled Trivial Format"], name))
                end)
                return
            end
        end
    end
end

-- On WoW Forever the player decides whether Story Mode marks the map: it
-- adds a waypoint, makes a quest the tracked one, turns on trivial quest
-- tracking or opens the map on the quest only while the world map's Quest
-- Objectives filter is on. Track Quest still watches the quest.
local function MapPinsWanted()
    if not (SM.Client and SM.Client.isForever) then return true end
    local value = GetCVar and GetCVar("questPOI")
    return value == nil or value == "1"
end

-- Where the map is restricted (SM.MapIsRestricted), a quest watch or a
-- waypoint set while the map is open redraws its pins inside Story Mode's
-- call, which the game blocks. Those wait until the map is closed; the
-- latest Track Quest wins.
local pendingMapWork, mapWaitTicker
local function WhenMapClosed(work)
    if not (SM.MapIsRestricted() and WorldMapFrame and WorldMapFrame:IsShown()) then
        work()
        return
    end
    pendingMapWork = work
    if mapWaitTicker then return end
    mapWaitTicker = C_Timer.NewTicker(0.25, function()
        if WorldMapFrame:IsShown() then return end
        mapWaitTicker:Cancel()
        mapWaitTicker = nil
        local run = pendingMapWork
        pendingMapWork = nil
        if run then run() end
    end)
end

-- Map data provider for the "begin tracking" ping. We can't parent an insecure
-- frame to WorldMapFrame.ScrollContainer.Child directly — that taints the secure
-- canvas and propagates into AreaPOI tooltip widgets. Going through a proper
-- MapCanvasDataProvider with a pin template is the supported path.

local hasMapCanvasPins = CreateFromMixins and MapCanvasPinMixin and MapCanvasDataProviderMixin
local GetPingProvider

if hasMapCanvasPins then
    StoryModePingPinMixin = CreateFromMixins(MapCanvasPinMixin)

function StoryModePingPinMixin:OnLoad()
    self:UseFrameLevelType("PIN_FRAME_LEVEL_AREA_POI")
    self:SetIgnoreGlobalPinScale(true)
    self.anim:SetScript("OnFinished", function()
        local map = self:GetMap()
        if map then map:RemovePin(self) end
    end)
end

function StoryModePingPinMixin:OnAcquired(x, y)
    self:SetPosition(x, y)
    self:SetAlpha(1)
    self.anim:Stop()
    self.anim:Play()
end

function StoryModePingPinMixin:OnReleased()
    self.anim:Stop()
end

local PingDataProviderMixin = CreateFromMixins(MapCanvasDataProviderMixin)

function PingDataProviderMixin:GetPinTemplate()
    return "StoryModePingPinTemplate"
end

function PingDataProviderMixin:RemoveAllData()
    self:GetMap():RemoveAllPinsByTemplate(self:GetPinTemplate())
end

function PingDataProviderMixin:RefreshAllData(fromOnShow)
    self:RemoveAllData()
    if self.pendingX and self.pendingY then
        self:GetMap():AcquirePin(self:GetPinTemplate(), self.pendingX, self.pendingY)
        self.pendingX, self.pendingY = nil, nil
    end
end

function PingDataProviderMixin:Ping(x, y)
    self.pendingX, self.pendingY = x, y
    self:RefreshAllData()
end

local pingProvider
GetPingProvider = function()
    if pingProvider then return pingProvider end
    if not WorldMapFrame then return nil end
    pingProvider = CreateFromMixins(PingDataProviderMixin)
    WorldMapFrame:AddDataProvider(pingProvider)
    return pingProvider
end
end

local function OpenStoryMap(mapID)
    if SM.MapIsRestricted() then return false end
    if WorldMapFrame then
        if not WorldMapFrame:IsShown() then
            if ToggleWorldMap then
                ToggleWorldMap()
            elseif ShowUIPanel then
                ShowUIPanel(WorldMapFrame)
            else
                WorldMapFrame:Show()
            end
        end

        if mapID and WorldMapFrame.SetMapID then
            WorldMapFrame:SetMapID(mapID)
        elseif mapID and C_Map and C_Map.OpenWorldMap then
            C_Map.OpenWorldMap(mapID)
        end
        return true
    end

    if OpenWorldMap then
        OpenWorldMap(mapID)
        return true
    elseif ToggleWorldMap then
        ToggleWorldMap()
        return true
    end
    return false
end

local function PingOnWorldMap(mapID, x, y)
    if not WorldMapFrame then return end
    PlaySound(SOUNDKIT.UI_MAP_WAYPOINT_SUPER_TRACK_ON or 167425)
    -- The player opens a restricted map; the waypoint is already on it.
    if SM.MapIsRestricted() then return end
    OpenStoryMap(mapID)

    -- Explorer mode opens the map without the gold ping on the spot.
    if SM.IsExplorerMode and SM.IsExplorerMode() then return end
    if not hasMapCanvasPins then return end
    local provider = GetPingProvider()
    if not provider then return end

    -- Defer so the canvas has finished switching to mapID before we acquire a pin.
    C_Timer.After(0.15, function()
        if not WorldMapFrame:IsShown() then return end
        provider:Ping(x, y)
    end)
end

-- Ask Blizzard where the quest's icon actually sits on the map. Works for
-- accepted quests (next-waypoint API, or the quest's icon on its own map)
-- and for offered quests visible on the given map (GetQuestsOnMap). Returns
-- nil if the engine doesn't know. live marks a spot the game gave.
local function QuestOnMap(qid, mapID)
    if not (mapID and mapID > 0 and C_QuestLog and C_QuestLog.GetQuestsOnMap) then return nil end
    for _, q in ipairs(C_QuestLog.GetQuestsOnMap(mapID) or {}) do
        if q.questID == qid and q.x and q.y then
            return { mapID = mapID, x = q.x, y = q.y, live = true }
        end
    end
    return nil
end

local function GetLiveQuestLocation(qid, mapHint)
    if not qid then return nil end

    local questMapID = C_QuestLog and C_QuestLog.GetQuestUiMapID and C_QuestLog.GetQuestUiMapID(qid)
    if questMapID and questMapID > 0 and C_QuestLog.GetNextWaypointForMap then
        local x, y = C_QuestLog.GetNextWaypointForMap(qid, questMapID)
        if x and y then return { mapID = questMapID, x = x, y = y, live = true } end
    end

    return QuestOnMap(qid, questMapID) or (mapHint ~= questMapID and QuestOnMap(qid, mapHint)) or nil
end

local function GetTrackedQuestID(quest)
    if not quest then return nil end
    local _, activeID = SM.IsQuestEntryInLog(quest)
    return activeID or quest.id
end

local function GetQuestLocation(data, quest)
    local questLocation = quest.mapID and quest.x and quest.y
        and SM.GetClientLocation({ mapID = quest.mapID, x = quest.x, y = quest.y }) or nil
    local npcLocation = data.npcLocations and SM.GetClientLocation(data.npcLocations[quest.npc]) or nil
    local mapHint = (questLocation and questLocation.mapID)
        or (npcLocation and npcLocation.mapID)
        or SM.GetClientMapID(data.startMapID)
    local qid = GetTrackedQuestID(quest)
    local live = GetLiveQuestLocation(qid, mapHint)
    if live then return live end

    if questLocation then return questLocation end

    if npcLocation then return npcLocation end

    if data.startQuest and quest.id == data.startQuest.id and data.startMapID and data.startX and data.startY then
        return SM.GetClientLocation({ mapID = data.startMapID, x = data.startX, y = data.startY })
    end

    return nil
end

local function IsGuidanceQuestPending(guidanceQuest)
    if type(guidanceQuest) ~= "table" then return false end
    -- A guidance quest for the other faction (or race) isn't the player's to do.
    if not SM.IsQuestForPlayer(guidanceQuest) then return false end
    if guidanceQuest.id and SM.IsQuestComplete(guidanceQuest.id) then return false end
    return true
end

local function GetQuestGuidanceOverride(quest)
    if type(quest) ~= "table" then return nil end
    if SM.IsQuestEntryInLog(quest) then return nil end
    if quest.id and SM.IsQuestComplete(quest.id) then return nil end

    if type(quest.guidanceQuests) == "table" then
        for _, guidanceQuest in ipairs(quest.guidanceQuests) do
            if IsGuidanceQuestPending(guidanceQuest) then
                return guidanceQuest
            end
        end
    end

    local guidanceQuest = quest.guidanceQuest
    if IsGuidanceQuestPending(guidanceQuest) then return guidanceQuest end
    return nil
end

local function TrackResult(kind, questID, loc, openedQuestLog, questOverride)
    return {
        kind = kind,
        questID = questID,
        mapID = loc and loc.mapID or nil,
        location = loc,
        openedQuestLog = openedQuestLog == true,
        quest = questOverride,
    }
end

function SM.SetWaypointForQuest(data, quest)
    if not quest then return TrackResult("no_location") end

    if SM.IsClassicClient() then
        local inLog, activeQuestID = SM.IsQuestEntryInLog(quest)
        if inLog then
            if activeQuestID and SM.OpenQuestLogToQuest(activeQuestID) then
                return TrackResult("classic_in_log_opened", activeQuestID, nil, true)
            end
            return TrackResult("classic_in_log", activeQuestID)
        end
        local guidanceQuest = GetQuestGuidanceOverride(quest)
        if guidanceQuest then
            return TrackResult("classic_guidance", nil, GetQuestLocation(data, guidanceQuest), false, guidanceQuest)
        end
        return TrackResult("classic_guidance", GetTrackedQuestID(quest))
    end

    local pinsWanted = MapPinsWanted()
    if pinsWanted then EnsureTrivialQuestsVisible() end

    local inLog, logQuestID = SM.IsQuestEntryInLog(quest)
    if inLog then
        local qid = GetTrackedQuestID(quest)
        WhenMapClosed(function()
            SM.AddQuestWatch(qid)
            if pinsWanted and C_SuperTrack and C_SuperTrack.SetSuperTrackedQuestID then
                C_SuperTrack.SetSuperTrackedQuestID(qid)
            end
        end)
        -- On WoW Forever the quest opened in the quest log beside the map, as
        -- it does on Classic, until the map became restricted there; where it
        -- still isn't, its details turn the map to the quest's zone and close
        -- when the map moves on, so the ping only goes on that map.
        local opened = SM.Client.isForever and SM.OpenQuestLogToQuest(logQuestID or qid) or false
        local loc = GetQuestLocation(data, quest)
        local shownMapID = opened and WorldMapFrame and WorldMapFrame.GetMapID and WorldMapFrame:GetMapID()
        if loc and (not opened or shownMapID == loc.mapID) then
            PingOnWorldMap(loc.mapID, loc.x, loc.y)
        end
        -- Not followed without map pins, so it points to the quest log.
        return TrackResult(pinsWanted and "supertracked" or "classic_in_log", qid, loc, opened)
    end

    local guidanceQuest = GetQuestGuidanceOverride(quest)
    local trackQuest = guidanceQuest or quest
    local loc = GetQuestLocation(data, trackQuest)
    local qid = GetTrackedQuestID(trackQuest)

    local superTrackOffer = pinsWanted and qid and C_SuperTrack and C_SuperTrack.SetSuperTrackedMapPin
        and Enum and Enum.SuperTrackingMapPinType and Enum.SuperTrackingMapPinType.QuestOffer
    local setWaypoint = pinsWanted and loc and C_Map and C_Map.CanSetUserWaypointOnMap and C_Map.CanSetUserWaypointOnMap(loc.mapID)
        and UiMapPoint and C_Map.SetUserWaypoint
    WhenMapClosed(function()
        if superTrackOffer then
            C_SuperTrack.SetSuperTrackedMapPin(Enum.SuperTrackingMapPinType.QuestOffer, qid)
        end
        if setWaypoint then
            C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(loc.mapID, loc.x, loc.y))
            if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
                C_SuperTrack.SetSuperTrackedUserWaypoint(true)
            end
        end
    end)

    if setWaypoint then
        PingOnWorldMap(loc.mapID, loc.x, loc.y)
        return TrackResult("waypoint", qid, loc, false, guidanceQuest)
    end

    if loc then
        PingOnWorldMap(loc.mapID, loc.x, loc.y)
        return TrackResult("waypoint_approx", qid, loc, false, guidanceQuest)
    end

    local startMapID = SM.GetClientMapID(data.startMapID)
    if startMapID then
        OpenStoryMap(startMapID)
    end
    return TrackResult("no_location", qid, nil, false, guidanceQuest)
end

-- Where Story Mode may not open the world map (SM.MapIsRestricted), the
-- game can, in Blizzard's own code, when an action button acts after the
-- click has tracked the quest (Map buttons, TrackButtons.lua). Neither does
-- where the map isn't restricted (Story Mode opens it there) or without map
-- pins (the Quest Objectives filter is off).
local function MapActionWanted()
    return SM.MapIsRestricted() and MapPinsWanted()
end

-- A quest in the log opens on the map as a click on its line in the
-- objective tracker does (QuestMapFrame_OpenToQuestDetails): the map turns
-- to the quest, with its details and its objectives marked. This is that
-- line's button, for the action button to click, or nil where the tracker
-- doesn't show the quest (not watched until this click, collapsed, or out
-- of room).
local TRACKER_MODULES = { "QuestObjectiveTracker", "CampaignQuestObjectiveTracker" }
function SM.GetTrackerQuestButton(result)
    if type(result) ~= "table" or result.kind ~= "supertracked" or not result.questID then return nil end
    if not MapActionWanted() then return nil end
    for _, name in ipairs(TRACKER_MODULES) do
        local module = _G[name]
        local block = type(module) == "table" and module.GetExistingBlock and module:GetExistingBlock(result.questID)
        local header = type(block) == "table" and block.HeaderButton
        if header and header.Click then return header end
    end
    return nil
end

-- Otherwise the game's /mappin command sets a waypoint, opens the map on its
-- zone and pings it. For a quest in the log only where the game says where
-- it is (live): the spot in Story Mode's data is where the quest is given,
-- not its objectives. nil without a spot a waypoint can go.
function SM.GetMapPinMacro(result)
    local loc = type(result) == "table" and result.location
    if not (loc and loc.mapID and loc.x and loc.y) then return nil end
    if result.kind == "supertracked" and not loc.live then return nil end
    if not MapActionWanted() then return nil end
    local command = SLASH_MAPPIN1
    if type(command) ~= "string" or not (SlashCmdList and SlashCmdList.MAPPIN) then return nil end
    if not (C_Map and C_Map.CanSetUserWaypointOnMap and C_Map.CanSetUserWaypointOnMap(loc.mapID)) then return nil end
    return ("%s %d %.2f %.2f"):format(command, loc.mapID, loc.x * 100, loc.y * 100)
end

-- A quest in the log is followed itself, so the waypoint /mappin set for it
-- only marks the map while it's open. Once the map has opened and closed
-- again, it goes, and the waypoint the player had before comes back. One
-- the player set meanwhile (ctrl-clicking the map) stays.
local mapPinWatch
function SM.ClearMapPinAfterMap(result)
    local loc = type(result) == "table" and result.location
    if not (loc and C_Map and C_Map.GetUserWaypoint and WorldMapFrame) then return end
    if mapPinWatch then mapPinWatch:Cancel() end
    local previous = C_Map.GetUserWaypoint()
    local opened, waited = false, 0
    local watch
    watch = C_Timer.NewTicker(0.25, function()
        if WorldMapFrame:IsShown() then
            opened = true
            return
        end
        waited = waited + 1
        -- The map never opened (the macro didn't run): leave things be.
        if not opened and waited < 8 then return end
        watch:Cancel()
        if mapPinWatch == watch then mapPinWatch = nil end
        if not opened then return end
        local current = C_Map.GetUserWaypoint()
        local pos = current and current.position
        if not (pos and current.uiMapID == loc.mapID
            and math.abs(pos.x - loc.x) < 0.001 and math.abs(pos.y - loc.y) < 0.001) then
            return
        end
        if previous and C_Map.SetUserWaypoint then
            C_Map.SetUserWaypoint(previous)
        elseif C_Map.ClearUserWaypoint then
            C_Map.ClearUserWaypoint()
        end
    end)
    mapPinWatch = watch
end

local function GetZoneName(mapID)
    local info = mapID and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
    return info and info.name or nil
end

local TRACK_LOCATION_COLOR = "|cffffffff"
local TRACK_NPC_COLOR = "|cffffd200"

local function ColorTrackingNPC(text)
    return text and (TRACK_NPC_COLOR .. text .. "|r") or nil
end

local function ColorTrackingLocation(text)
    return text and (TRACK_LOCATION_COLOR .. text .. "|r") or nil
end

local function GetLocationText(data, quest, loc)
    if quest and quest.location then
        return ColorTrackingLocation(quest.location)
    end

    if loc and loc.location then
        return ColorTrackingLocation(L[loc.location] or loc.location)
    end

    local zone = loc and GetZoneName(loc.mapID) or nil
    if zone then
        return ColorTrackingLocation(zone)
    end

    if data and data.startQuest and quest and quest.id == data.startQuest.id and data.startQuest.location then
        return ColorTrackingLocation(data.startQuest.location)
    end

    return nil
end

local function GetTrackingHintText(quest, printQuest)
    if not printQuest then return nil end
    if printQuest.trackingHintFormat then
        local linkedQuest = printQuest.trackingHintQuestID or printQuest or quest
        local linkedQuestName = printQuest.trackingHintQuestName or printQuest.name or (quest and quest.name)
        local Q = SM.GetQuestChatLink(linkedQuest, linkedQuestName)
        local place = ColorTrackingLocation(printQuest.trackingHintPlace)
        local npc = ColorTrackingNPC(printQuest.trackingHintNPC)
        local destination = ColorTrackingLocation(printQuest.trackingHintDestination)
        return string.format(L[printQuest.trackingHintFormat] or printQuest.trackingHintFormat, Q or "", place or "", npc or "", destination or "")
    end
    return printQuest.trackingHint
end

-- What's left of a quest in the log, as the objective tracker shows it:
-- its objectives still to do, or once they're done, the game's line for
-- where to turn it in ("Return to Marshal McBride."). nil when the game
-- says neither.
local function GetQuestNextStep(questID)
    local logIndex = questID and SM.GetLogIndexForQuestID(questID)
    if not logIndex then return nil end
    local open, total = {}, 0
    local objectives = SM.GetQuestObjectives(questID)
    for _, objective in ipairs(type(objectives) == "table" and objectives or {}) do
        if type(objective.text) == "string" and objective.text ~= "" then
            total = total + 1
            if not objective.finished then open[#open + 1] = objective.text end
        end
    end
    local complete = (C_QuestLog and C_QuestLog.IsComplete and C_QuestLog.IsComplete(questID))
        or (total > 0 and #open == 0)
    if complete then
        local text = GetQuestLogCompletionText and GetQuestLogCompletionText(logIndex)
        if type(text) == "string" and text:find("%S") then return ColorTrackingLocation(text) end
        return L["Tracking Ready To Turn In"]
    end
    if #open == 0 then return nil end
    local list = table.concat(open, L["Tracking Objective Separator"])
    return L["Tracking Still To Do Format"]:format(ColorTrackingLocation(list))
end

function SM.PrintTrackResult(result, quest, data)
    local resultKind = type(result) == "table" and result.kind or result
    local printQuest = type(result) == "table" and result.quest or nil
    printQuest = printQuest or quest
    local P = L["Addon Prefix"]
    -- A quest in the log: what's left of it, rather than who gave it.
    if resultKind == "supertracked" or resultKind == "classic_in_log" or resultKind == "classic_in_log_opened" then
        local nextStep = GetQuestNextStep(type(result) == "table" and result.questID or nil)
        if nextStep then
            local format = resultKind == "supertracked" and L["Tracking Now Following Next Format"]
                or L["Tracking In Log Next Format"]
            print(P .. format:format(SM.GetQuestChatLink(printQuest, printQuest.name), nextStep))
            return
        end
    end
    local trackingHint = GetTrackingHintText(quest, printQuest)
    if trackingHint then
        print(P .. trackingHint)
        return
    end
    local loc = type(result) == "table" and result.location or GetQuestLocation(data, printQuest)
    local zone = loc and GetZoneName(loc.mapID) or nil
    local place = GetLocationText(data, printQuest, loc)
    local Q = SM.GetQuestChatLink(printQuest, printQuest.name)
    local NPC = ColorTrackingNPC(printQuest.npc)
    local Z = zone and ("|cff64b5f6" .. zone .. "|r") or nil
    local CH = printQuest._isPrerequisiteForChapter and ("|cffffd200" .. printQuest._isPrerequisiteForChapter .. "|r") or nil

    if resultKind == "classic_in_log" or resultKind == "classic_in_log_opened" then
        print(P .. string.format(L["Tracking Classic In Log Format"], Q))
    elseif resultKind == "classic_guidance" then
        if CH then
            if place then
                print(P .. string.format(L["Tracking Classic Prereq Place Format"], CH, Q, place))
            else
                print(P .. string.format(L["Tracking Prereq Format"], CH, Q))
            end
            return
        elseif NPC and place then
            print(P .. string.format(L["Tracking Classic Find NPC Place Format"], NPC, place, Q))
        elseif NPC then
            print(P .. string.format(L["Tracking Classic Find NPC Format"], NPC, Q))
        elseif place then
            print(P .. string.format(L["Tracking Classic Find Place Format"], place, Q))
        else
            print(P .. string.format(L["Tracking Classic Begin Format"], Q))
        end
    elseif resultKind == "supertracked" then
        if NPC and place then
            print(P .. string.format(L["Tracking Now Following NPC Place Format"], Q, NPC, place))
        elseif NPC and Z then
            print(P .. string.format(L["Tracking Now Following NPC Zone Format"], Q, NPC, Z))
        else
            print(P .. string.format(L["Tracking Now Following Format"], Q))
        end
    elseif resultKind == "waypoint" or resultKind == "waypoint_approx" then
        if CH then
            if place then
                print(P .. string.format(L["Tracking Classic Prereq Place Format"], CH, Q, place))
            elseif Z then
                print(P .. string.format(L["Tracking Prereq Zone Format"], CH, Q, Z))
            else
                print(P .. string.format(L["Tracking Prereq Format"], CH, Q))
            end
            return
        end
        if NPC and place then
            print(P .. string.format(L["Tracking Classic Find NPC Place Format"], NPC, place, Q))
        elseif NPC and Z then
            print(P .. string.format(L["Tracking Seek NPC Zone Format"], NPC, Z, Q))
        elseif NPC then
            print(P .. string.format(L["Tracking Seek NPC Format"], NPC, Q))
        elseif place then
            print(P .. string.format(L["Tracking Classic Find Place Format"], place, Q))
        else
            print(P .. string.format(L["Tracking Begin Format"], Q))
        end
    elseif resultKind == "no_location" then
        if CH then
            if place then
                print(P .. string.format(L["Tracking Classic Prereq Place Format"], CH, Q, place))
            else
                print(P .. string.format(L["Tracking Prereq Format"], CH, Q))
            end
            return
        end
        if NPC and place then
            print(P .. string.format(L["Tracking Classic Find NPC Place Format"], NPC, place, Q))
        elseif NPC then
            print(P .. string.format(L["Tracking Seek NPC Format"], NPC, Q))
        elseif place then
            print(P .. string.format(L["Tracking Classic Find Place Format"], place, Q))
        else
            print(P .. string.format(L["Tracking Begin Format"], Q))
        end
    else
        if CH then
            if place then
                print(P .. string.format(L["Tracking Classic Prereq Place Format"], CH, Q, place))
            elseif Z then
                print(P .. string.format(L["Tracking Prereq Zone Format"], CH, Q, Z))
            else
                print(P .. string.format(L["Tracking Prereq Format"], CH, Q))
            end
            return
        end
        if NPC and place then
            print(P .. string.format(L["Tracking Classic Find NPC Place Format"], NPC, place, Q))
        elseif NPC and Z then
            print(P .. string.format(L["Tracking Next NPC Zone Format"], Q, NPC, Z))
        elseif NPC then
            print(P .. string.format(L["Tracking Next NPC Format"], Q, NPC))
        elseif place then
            print(P .. string.format(L["Tracking Classic Find Place Format"], place, Q))
        else
            print(P .. string.format(L["Tracking Next Format"], Q))
        end
    end
end
