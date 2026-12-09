-- The harness's mappin test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

local function out(s) io.stdout:write(s .. "\n") end
print = function(...)
    local t = {}
    for i = 1, select("#", ...) do t[#t + 1] = tostring(select(i, ...)) end
    io.stdout:write("CHAT: " .. table.concat(t, " "):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h(.-)|h", "%1") .. "\n")
end
rawset(C_XMLUtil, "GetTemplateInfo", function() return {} end)
SM.GetNumTrackingTypes = function() return 0 end
SLASH_MAPPIN1 = "/mappin"
rawset(SlashCmdList, "MAPPIN", function() end)
CVARS.questPOI = os.getenv("QUESTPOI") or "1"
local waypoint, superWaypoint, superQuest
rawset(C_Map, "CanSetUserWaypointOnMap", function() return true end)
rawset(C_Map, "SetUserWaypoint", function(p) waypoint = p end)
rawset(C_Map, "GetUserWaypoint", function() return waypoint end)
rawset(C_Map, "ClearUserWaypoint", function() waypoint = nil end)
rawset(C_SuperTrack, "SetSuperTrackedUserWaypoint", function(v) superWaypoint = v end)
rawset(C_SuperTrack, "SetSuperTrackedQuestID", function(v) superQuest = v end)
UiMapPoint = { CreateFromCoordinates = function(m, x, y) return { uiMapID = m, position = { x = x, y = y } } end }
WorldMapFrame = CreateFrame("Frame", "WorldMapFrame"); WorldMapFrame:Hide()
local tickers = {}
C_Timer.NewTicker = function(_, fn) local t = { Cancel = function(self) self.cancelled = true end }; tickers[#tickers + 1] = { t = t, fn = fn }; return t end
local function tick() for _, k in ipairs(tickers) do if not k.t.cancelled then k.fn() end end end
if os.getenv("PREV") then waypoint = UiMapPoint.CreateFromCoordinates(1453, 0.5, 0.5) end
local inLog = tonumber(os.getenv("IN_LOG") or "")
if inLog then
    rawset(C_QuestLog, "GetLogIndexForQuestID", function(id) return id == inLog and 1 or nil end)
    -- LIVE=0: the game gives no spot for it (as on Forever)
    if os.getenv("LIVE") ~= "0" then
        rawset(C_QuestLog, "GetQuestUiMapID", function(id) return id == inLog and 1436 or nil end)
        rawset(C_QuestLog, "GetNextWaypointForMap", function(id) return 0.42, 0.65 end)
    else
        rawset(C_QuestLog, "GetQuestUiMapID", function() return 0 end)
        rawset(C_QuestLog, "GetNextWaypointForMap", function() return nil end)
        rawset(C_QuestLog, "GetQuestsOnMap", function() return {} end)
    end
end
-- OBJ=open|done|donetext: the quest's objectives in the log
local obj = os.getenv("OBJ")
if obj then
    rawset(C_QuestLog, "GetQuestObjectives", function()
        if obj == "open" then
            return { { text = "Kobold Vermin slain: 3/10", finished = false }, { text = "Gold Dust: 8/8", finished = true }, { text = "Candle: 0/8", finished = false } }
        end
        return { { text = "Kobold Vermin slain: 10/10", finished = true } }
    end)
    rawset(C_QuestLog, "IsComplete", function() return obj ~= "open" end)
    GetQuestLogCompletionText = function() return obj == "donetext" and "Return to Marshal McBride at Northshire Abbey." or nil end
end
-- TRACKER=1: the objective tracker shows the quest
local trackerHeader = CreateFrame("Button", "FakeTrackerHeader")
QuestObjectiveTracker = { GetExistingBlock = function(_, id)
    if os.getenv("TRACKER") == "1" and id == inLog then return { HeaderButton = trackerHeader } end
end }
CampaignQuestObjectiveTracker = { GetExistingBlock = function() return nil end }
local data
for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == os.getenv("STORY") then data = d end end
SM.ShowStoryModeFrame(); flush()
SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("progress"); SM.LayoutDetailTab(); flush()
SM.SetProgressSelectedChapter(tonumber(os.getenv("CHAPTER") or "1")); SM.LayoutSelectedChapter(); flush()
local storyFrame = SM.GetStoryModeFrame()
local which = os.getenv("CLICK") or "track"
if which == "story" then
    SM.SetActiveTab("story"); SM.LayoutDetailTab(); flush()
    local btn = SM.DetailUI.sTrackBtn
    out(("story button %q opensMap=%s useOnKeyDown=%s shown=%s enabled=%s overlay shown=%s"):format(tostring(btn:GetText()), tostring(btn.opensMap), tostring(btn:GetAttribute("useOnKeyDown")), tostring(btn.__shown), tostring(btn:IsEnabled()), tostring(SM.DetailUI.sTrackBtnSecure.__shown)))
    out("scripts: OnClick=" .. tostring(btn.__scripts.OnClick ~= nil) .. " PreClick=" .. tostring(btn.__scripts.PreClick ~= nil) .. " PostClick=" .. tostring(btn.__scripts.PostClick ~= nil))
    local handler = btn.opensMap and btn.__scripts.PreClick or btn.__scripts.OnClick
    handler(btn, "LeftButton", false); flush()
    out("after click: type=" .. tostring(btn:GetAttribute("type")) .. " macrotext=" .. tostring(btn:GetAttribute("macrotext")) .. " window shown=" .. tostring(storyFrame:IsShown()))
    out("waypoint=" .. (waypoint and ("%d %.4f %.4f"):format(waypoint.uiMapID, waypoint.position.x, waypoint.position.y) or "none") .. " superWaypoint=" .. tostring(superWaypoint) .. " superQuest=" .. tostring(superQuest))
    if btn.__scripts.PostClick then btn.__scripts.PostClick(btn, "LeftButton", false) end
    out("after PostClick: type=" .. tostring(btn:GetAttribute("type")) .. " window shown=" .. tostring(storyFrame:IsShown()))
    os.exit(0)
end
for _, o in ipairs(ALL_OBJECTS) do
    local q = rawget(o, "questEntry")
    if rawget(o, "isLegacyCard") and q and o.__shown and (not inLog or q.id == inLog) then
        local btn = which == "card" and o or o.trackButton
        out(("card %q opensMap=%s track opensMap=%s useOnKeyDown=%s"):format(q.name, tostring(o.opensMap), tostring(o.trackButton.opensMap), tostring(btn:GetAttribute("useOnKeyDown"))))
        out("scripts: OnClick=" .. tostring(btn.__scripts.OnClick ~= nil) .. " PreClick=" .. tostring(btn.__scripts.PreClick ~= nil) .. " PostClick=" .. tostring(btn.__scripts.PostClick ~= nil))
        o.expandable = false
        btn.__scripts.PreClick(btn, "LeftButton", false); flush()
        out("after PreClick: type=" .. tostring(btn:GetAttribute("type")) .. " macrotext=" .. tostring(btn:GetAttribute("macrotext")) .. " clickbutton=" .. tostring(btn:GetAttribute("clickbutton") == trackerHeader and "tracker line" or btn:GetAttribute("clickbutton")) .. " window shown=" .. tostring(storyFrame:IsShown()))
        out("waypoint=" .. (waypoint and ("%d %.4f %.4f"):format(waypoint.uiMapID, waypoint.position.x, waypoint.position.y) or "none") .. " superWaypoint=" .. tostring(superWaypoint) .. " superQuest=" .. tostring(superQuest))
        local macro = btn:GetAttribute("macrotext")
        if btn.__scripts.PostClick then btn.__scripts.PostClick(btn, "LeftButton", false) end
        out("after PostClick: type=" .. tostring(btn:GetAttribute("type")) .. " clickbutton=" .. tostring(btn:GetAttribute("clickbutton")) .. " window shown=" .. tostring(storyFrame:IsShown()))
        if inLog then
            -- the macro: /mappin sets its waypoint and opens the map
            local m, x, y = tostring(macro or ""):match("(%d+) ([%d.]+) ([%d.]+)")
            if m then waypoint = UiMapPoint.CreateFromCoordinates(tonumber(m), tonumber(x) / 100, tonumber(y) / 100) end
            tick(); WorldMapFrame:Show(); tick(); tick()
            out("map open: waypoint=" .. (waypoint and "set" or "none"))
            WorldMapFrame:Hide(); tick()
            out("map closed: waypoint=" .. (waypoint and ("%d %.4f %.4f"):format(waypoint.uiMapID, waypoint.position.x, waypoint.position.y) or "none"))
        end
        break
    end
end
os.exit(0)
