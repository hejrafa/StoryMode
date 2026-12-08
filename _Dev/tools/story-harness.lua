-- Loads Story Mode under a fake WoW API: every frame, texture and font string
-- is a stub that records the calls made on it, the game's quest log and
-- settings are tables, and C_Timer runs when the harness says. Lua 5.3 or
-- newer (story-progress-check.mjs finds one).
--
--   lua _Dev/tools/story-harness.lua <addon root> <toc> <client> <trace out>
--       [faction] [mode] [race file] [sex]
--
-- client: retail, forever, classic or tbc. faction: Alliance or Horde. race
-- file: UnitRace's (Human, Scourge, Skyborne...). sex: 2 male, 3 female.
-- CLASS (environment): the class file (MAGE). LEVEL: the level (30). With no
-- mode it drives the Progress tab and writes every recorded call to <trace
-- out>, so two runs can be compared. A mode runs one probe and exits:
--   progresscheck   the story checks story-progress-check.mjs runs for every
--                   race and class: PROBLEM lines (see the mode)
--   prereqcheck     the prerequisite checks story-prerequisite-check.mjs runs
--                   for every race and class (see the mode)
--   locks           a story's cards as a character with these quests done and
--                   in the log sees them, with the story's next quest: STORY,
--                   DONE, INLOG, CHAPTERS (their names), TRACK=a quest ID for
--                   what Track Quest says
--   finishcheck     replays a turn-in: STORY, DONE, INLOG, TURNIN, LAG=1
--   chapterinfo     a story's chapters for the character: STORY, ALL=1
--   leveltext       the class stories' level ranges as the cards show them
--   challenges      Legacy challenge cards per chapter: STORIES, EARNED and
--                   LEGACY_LUA, a file of the Legacy achievements' names and
--                   categories (LEGACY_NAMES, LEGACY_CATS, LEGACY_CAT_OF)
-- and the probes written for earlier UI work (mappin, search, narrator,
-- absvol, pageturn, dialogoff, sentences, midclick, fade, others, letterdone,
-- letter, sections, scrollreset, grouping, settings, journal), each reading
-- what its block says.
local root, tocName, client, traceOut, faction, mode, raceFile, sexArg = ...
faction = faction or "Alliance"
local unpack = table.unpack or unpack

local trace = {}
-- Lua 5.4 picks a new hash seed every run, so pairs() order changes from
-- run to run; walk keys in sorted order so two runs can be compared.
local rawpairs = pairs
local function keyOrder(k)
    local t = type(k)
    if t == "number" then return "1", k end
    if t == "string" then return "2", k end
    if t == "table" and rawget(k, "__oid") then return "3", rawget(k, "__oid") end
    return "4", tostring(k)
end
function pairs(t)
    local mt = getmetatable(t)
    if mt and mt.__pairs then return mt.__pairs(t) end
    local keys = {}
    for k in rawpairs(t) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b)
        local ta, va = keyOrder(a)
        local tb, vb = keyOrder(b)
        if ta ~= tb then return ta < tb end
        return va < vb
    end)
    local i = 0
    return function()
        i = i + 1
        local k = keys[i]
        if k == nil then return nil end
        return k, t[k]
    end, t, nil
end
local function rec(s) trace[#trace + 1] = s end

-- ── values ────────────────────────────────────────────────────────────────
local Obj = {}
local objCount = 0
local function ser(v)
    local t = type(v)
    if t == "table" and rawget(v, "__oid") then return "#" .. rawget(v, "__oid") end
    if t == "string" then return string.format("%q", v) end
    if t == "number" then
        if v == math.floor(v) then return string.format("%d", v) end
        return string.format("%.4f", v)
    end
    if t == "function" then return "fn" end
    if t == "table" then return "{}" end
    return tostring(v)
end
local function serArgs(...)
    local n = select("#", ...)
    local parts = {}
    for i = 1, n do parts[i] = ser((select(i, ...))) end
    return table.concat(parts, ",")
end

local methods = {}

COMBAT = false
BLOCKED = {}
local function isProtected(o)
    if rawget(o, "__explicit") then return true end
    for _, c in ipairs(rawget(o, "__children") or {}) do
        if isProtected(c) then return true end
    end
    return false
end
local RESTRICTED = { Show = true, Hide = true, SetShown = true, SetPoint = true, ClearAllPoints = true, SetAllPoints = true,
    SetSize = true, SetWidth = true, SetHeight = true, SetScale = true, SetParent = true, SetFrameLevel = true,
    SetFrameStrata = true, SetAttribute = true, EnableMouse = true, SetVerticalScroll = true }
local function guard(name, fn)
    return function(self, ...)
        if COMBAT and RESTRICTED[name] and isProtected(self) then
            local where = debug.traceback("", 2):match("\n%s*([^\n]-StoryMode[^\n]-%.lua:%d+)") or "?"
            local key = rawget(self, "__oid") .. ":" .. name .. " from " .. where
            BLOCKED[key] = (BLOCKED[key] or 0) + 1
            rec("BLOCKED " .. key)
            return
        end
        return fn(self, ...)
    end
end
ALL_OBJECTS = {}
-- Methods the addon itself puts on some frames and tests for.
ADDON_METHODS = {}
for _, name in ipairs({ "Advance", "Finish", "OnAcquired", "OnLoad", "OnPageChanged", "OnReleased", "Ping", "SetLegacyChallenge", "SetLegacyState", "SetListCardLit", "SpeakNext", "SpeakSegment", "RefreshAllData", "RemoveAllData" }) do ADDON_METHODS[name] = true end
local function newObj(kind, name, parent, template)
    objCount = objCount + 1
    local o = { __oid = kind .. objCount, __kind = kind, __shown = true, __scripts = {}, __parent = parent,
        __w = 0, __h = 0, __text = nil, __name = name, __alpha = 1, __level = 1, __color = { 1, 1, 1, 1 } }
    setmetatable(o, Obj)
    o.__explicit = template and tostring(template):match("^SecureActionButtonTemplate") and true or nil
    o.__children = {}
    if parent and rawget(parent, "__children") then table.insert(parent.__children, o) end
    ALL_OBJECTS[#ALL_OBJECTS + 1] = o
    if name then _G[name] = o end
    rec(("new %s %s %s parent=%s template=%s"):format(o.__oid, kind, tostring(name), parent and ser(parent) or "nil", tostring(template)))
    return o
end

-- An unknown key on an object is a child object (a template's CloseButton)
-- that also works as a method: obj:Foo(...) records the call.
Obj.__index = function(self, key)
    local m = methods[key]
    if m then return m end
    if type(key) ~= "string" then return nil end
    if key:match("^__") then return nil end
    -- The addon's own fields (node.isLegacyNode, card.icon) are lowercase
    -- and nil until the addon sets them; template children and widget
    -- methods are PascalCase.
    if key:match("^[%l_]") or ADDON_METHODS[key] then return nil end
    local child = setmetatable({ __oid = rawget(self, "__oid") .. "." .. key, __kind = "child", __shown = true,
        __scripts = {}, __w = 0, __h = 0, __alpha = 1, __level = 1, __color = { 1, 1, 1, 1 }, __parent = self }, Obj)
    rawset(self, key, child)
    return child
end
Obj.__call = function(self, owner, ...)
    local oid = rawget(self, "__oid")
    rec(("%s(%s)"):format(oid, serArgs(owner, ...)))
    -- A getter for a part of the frame (GetHighlightTexture, GetFontString,
    -- GetScrollChild) hands back that part.
    local name = oid:match("%.([%w_]+)$") or ""
    if name:match("^Get.*Texture$") or name:match("^Get.*FontString$") or name == "GetScrollChild"
        or name == "GetScrollBar" or name:match("^Get.*Button$") or name:match("^Get.*Frame$") then
        local part = rawget(self, "__part")
        if not part then
            part = setmetatable({ __oid = oid .. "()", __kind = "child", __shown = true, __scripts = {}, __w = 0, __h = 0,
                __alpha = 1, __level = 1, __color = { 1, 1, 1, 1 } }, Obj)
            rawset(self, "__part", part)
        end
        return part
    end
    return nil
end

local function recorder(name, ret)
    return function(self, ...)
        rec(("%s:%s(%s)"):format(rawget(self, "__oid"), name, serArgs(...)))
        if ret then return ret(self, ...) end
    end
end
local function getter(fn) return function(self, ...) return fn(self, ...) end end

methods.SetSize = recorder("SetSize", function(self, w, h) self.__w, self.__h = w or 0, h or w or 0 end)
methods.SetWidth = recorder("SetWidth", function(self, w) self.__w = w or 0 end)
methods.SetHeight = recorder("SetHeight", function(self, h) self.__h = h or 0 end)
methods.GetWidth = getter(function(self) return (self.__w and self.__w > 0) and self.__w or 300 end)
methods.GetHeight = getter(function(self) return (self.__h and self.__h > 0) and self.__h or 20 end)
methods.GetSize = getter(function(self) return methods.GetWidth(self), methods.GetHeight(self) end)
methods.GetTop = getter(function() return 500 end)
methods.GetBottom = getter(function() return 100 end)
methods.GetLeft = getter(function() return 0 end)
methods.GetRight = getter(function() return 300 end)
methods.GetCenter = getter(function() return 150, 300 end)
methods.GetRect = getter(function(self) return 0, 100, methods.GetWidth(self), methods.GetHeight(self) end)
methods.GetEffectiveScale = getter(function() return 1 end)
methods.GetScale = getter(function() return 1 end)
methods.Show = recorder("Show", function(self) self.__shown = true end)
methods.Hide = recorder("Hide", function(self) self.__shown = false end)
methods.SetShown = recorder("SetShown", function(self, v) self.__shown = not not v end)
methods.IsShown = getter(function(self) return self.__shown end)
methods.IsVisible = getter(function(self) return self.__shown end)
methods.SetAlpha = recorder("SetAlpha", function(self, a) self.__alpha = a end)
methods.GetAlpha = getter(function(self) return self.__alpha end)
methods.SetText = recorder("SetText", function(self, t) self.__text = t end)
methods.SetFormattedText = recorder("SetFormattedText", function(self, f, ...) self.__text = string.format(f, ...) end)
methods.GetText = getter(function(self) return self.__text end)
methods.GetStringWidth = getter(function(self) return #(self.__text or "") * 6 end)
methods.GetUnboundedStringWidth = methods.GetStringWidth
methods.GetStringHeight = getter(function() return 14 end)
methods.GetLineHeight = getter(function() return 14 end)
methods.GetNumLines = getter(function() return 1 end)
methods.IsTruncated = getter(function() return false end)
methods.GetFont = getter(function() return "Fonts\\FRIZQT__.TTF", 12, "" end)
methods.GetFontObject = getter(function() return nil end)
methods.GetName = getter(function(self) return self.__name end)
methods.GetParent = getter(function(self) return self.__parent end)
methods.SetParent = recorder("SetParent", function(self, p) self.__parent = p end)
methods.GetObjectType = getter(function(self) return self.__kind end)
methods.IsObjectType = getter(function(self, t) return self.__kind == t end)
methods.GetFrameLevel = getter(function(self) return self.__level end)
methods.SetFrameLevel = recorder("SetFrameLevel", function(self, l) self.__level = l end)
methods.GetFrameStrata = getter(function() return "HIGH" end)
methods.SetVertexColor = recorder("SetVertexColor", function(self, r, g, b, a) self.__color = { r, g, b, a or 1 } end)
methods.GetVertexColor = getter(function(self) return unpack(self.__color) end)
methods.GetTextColor = methods.GetVertexColor
methods.SetTextColor = recorder("SetTextColor", function(self, r, g, b, a) self.__color = { r, g, b, a or 1 } end)
methods.SetScript = recorder("SetScript", function(self, n, fn) self.__scripts[n] = fn end)
methods.GetScript = getter(function(self, n) return self.__scripts[n] end)
methods.HookScript = recorder("HookScript", function(self, n, fn)
    local old = self.__scripts[n]
    self.__scripts[n] = old and function(...) old(...); fn(...) end or fn
end)
methods.HasScript = getter(function() return true end)
methods.IsMouseOver = getter(function() return false end)
methods.IsEnabled = getter(function(self) return self.__enabled ~= false end)
methods.Enable = recorder("Enable", function(self) self.__enabled = true end)
methods.Disable = recorder("Disable", function(self) self.__enabled = false end)
methods.SetEnabled = recorder("SetEnabled", function(self, v) self.__enabled = not not v end)
methods.GetChecked = getter(function() return false end)
methods.GetVerticalScroll = getter(function() return 0 end)
methods.GetVerticalScrollRange = getter(function() return 0 end)
methods.GetChildren = getter(function() return end)
methods.GetRegions = getter(function() return end)
methods.GetNumPoints = getter(function() return 1 end)
methods.GetPoint = getter(function(self) return "CENTER", self.__parent, "CENTER", 0, 0 end)
methods.GetTexture = getter(function(self) return self.__tex end)
methods.SetTexture = recorder("SetTexture", function(self, t) self.__tex = t; return true end)
methods.SetAtlas = recorder("SetAtlas", function(self, a) self.__tex = a; return true end)
methods.GetAtlas = getter(function(self) return self.__tex end)
methods.GetID = getter(function(self) return self.__idnum or 0 end)
methods.SetID = recorder("SetID", function(self, n) self.__idnum = n end)
methods.RegisterEvent = recorder("RegisterEvent", function(self, e) self.__events = self.__events or {}; self.__events[e] = true end)
methods.IsEventRegistered = getter(function(self, e) return self.__events and self.__events[e] or false end)
methods.GetAttribute = getter(function(self, k) return self.__attrs and self.__attrs[k] end)
methods.SetAttribute = recorder("SetAttribute", function(self, k, v) self.__attrs = self.__attrs or {}; self.__attrs[k] = v end)
for _, kind in ipairs({ "Texture", "FontString", "MaskTexture", "Line", "AnimationGroup", "Animation" }) do
    methods["Create" .. kind] = function(self, name, ...)
        rec(("%s:Create%s(%s)"):format(rawget(self, "__oid"), kind, serArgs(name, ...)))
        local o = newObj(kind, nil, self)
        return o
    end
end

for _, name in ipairs({ "Show", "Hide", "SetShown", "SetPoint", "ClearAllPoints", "SetAllPoints", "SetSize", "SetWidth", "SetHeight", "SetScale", "SetParent", "SetFrameLevel", "SetFrameStrata", "SetAttribute", "EnableMouse", "SetVerticalScroll" }) do
    methods[name] = guard(name, methods[name] or recorder(name))
end
-- ── globals ───────────────────────────────────────────────────────────────
local function stubNamespace(path)
    return setmetatable({}, {
        __index = function(t, k)
            local v = stubNamespace(path .. "." .. tostring(k)); rawset(t, k, v); return v
        end,
        __call = function() return nil end,
    })
end

UIParent = newObj("Frame", "UIParent")
WorldFrame = newObj("Frame", "WorldFrame")
Minimap = newObj("Frame", "Minimap")
GameTooltip = newObj("GameTooltip", "GameTooltip")
function CreateFrame(kind, name, parent, template)
    return newObj(kind, name, parent, template)
end
local timers = {}
C_Timer = {
    After = function(_, fn) timers[#timers + 1] = fn end,
    NewTimer = function(_, fn) timers[#timers + 1] = fn; return { Cancel = function() end, IsCancelled = function() return false end } end,
    NewTicker = function() return { Cancel = function() end, IsCancelled = function() return false end } end,
}
CVARS = { Sound_DialogVolume = "0.8", Sound_MusicVolume = "1", Sound_AmbienceVolume = "0.5", Sound_SFXVolume = "0.9" }
GetCVar = function(k) return CVARS[k] end
SetCVar = function(k, v) CVARS[k] = tostring(v) end
local function flushOnce()
    local run = timers; timers = {}
    for _, fn in ipairs(run) do fn() end
end
local function flush()
    for _ = 1, 400 do
        if #timers == 0 then return end
        local run = timers; timers = {}
        for _, fn in ipairs(run) do fn() end
    end
end

unpack = table.unpack or unpack
loadstring = loadstring or load
strsplit = function(sep, s, limit)
    local out = {}
    for piece in (s .. sep):gmatch("(.-)" .. sep:gsub("%p", "%%%0")) do out[#out + 1] = piece end
    return unpack(out)
end
strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
strjoin = function(sep, ...) return table.concat({ ... }, sep) end
tinsert, tremove, wipe = table.insert, table.remove, function(t) for k in pairs(t) do t[k] = nil end return t end
format, gsub, strfind, strlower, strupper, strsub, strlen, strmatch, gmatch, strrep, strbyte, strchar =
    string.format, string.gsub, string.find, string.lower, string.upper, string.sub, string.len, string.match, string.gmatch, string.rep, string.byte, string.char
floor, ceil, abs, max, min, sqrt = math.floor, math.ceil, math.abs, math.max, math.min, math.sqrt
string.trim = strtrim
string.split = function(s, sep) return strsplit(sep, s) end
table.wipe = wipe
GetTime = function() return 1000 end
GetServerTime = function() return 1700000000 end
time = os.time
date = os.date
debugprofilestop = function() return 0 end
hooksecurefunc = function() end
issecurevariable = function() return true end
InCombatLockdown = function() return COMBAT end
securecall = function(fn, ...) if type(fn) == "function" then return fn(...) end end
geterrorhandler = function() return function(e) error(e) end end
seterrorhandler = function() end
print = function() end
CopyTable = function(t) local o = {} for k, v in pairs(t) do o[k] = type(v) == "table" and CopyTable(v) or v end return o end
Mixin = function(o, ...) for _, m in ipairs({ ... }) do for k, v in pairs(m) do o[k] = v end end return o end
CreateFromMixins = function(...) return Mixin({}, ...) end
CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a, GetRGB = function() return r, g, b end, GetRGBA = function() return r, g, b, a end, WrapTextInColorCode = function(_, s) return s end, GenerateHexColor = function() return "ffffffff" end } end
GetLocale = function() return "enUS" end
GetRealmName = function() return "Realm" end
UnitName = function() return "Tester" end
UnitGUID = function() return nil end
UnitFactionGroup = function() return faction, faction end
UnitRace = function() if raceFile then return raceFile, raceFile, 1 end if faction == "Horde" then return "Undead", "Scourge", 5 end return "Human", "Human", 1 end
UnitClass = function()
    local ids = { WARRIOR = 1, PALADIN = 2, HUNTER = 3, ROGUE = 4, PRIEST = 5, DEATHKNIGHT = 6, SHAMAN = 7, MAGE = 8,
        WARLOCK = 9, MONK = 10, DRUID = 11, DEMONHUNTER = 12, EVOKER = 13 }
    local c = os.getenv("CLASS")
    if c and ids[c] then return c:sub(1, 1) .. c:sub(2):lower(), c, ids[c] end
    return "Warlock", "WARLOCK", 9
end
IsPlayerSpell = function(id) for d in (os.getenv("PROF_SPELL") or ""):gmatch("%d+") do if tonumber(d) == id then return true end end return false end
UnitLevel = function() return tonumber(os.getenv("LEVEL") or "") or 30 end
UnitSex = function() return tonumber(sexArg) or 2 end
UnitExists = function() return false end
IsAddOnLoaded = function() return false end
GetAddOnMetadata = function() return "test" end
UISpecialFrames = {}
SlashCmdList = {}
StaticPopupDialogs = {}
StoryModeDB = nil
StoryModeCharDB = nil
GetAchievementInfo = function(id) return id, "Achievement " .. id, 10, false, nil, nil, nil, "desc", 0, 134400, "", false, false, nil end
GetAchievementNumCriteria = function() return 0 end
GetAchievementCriteriaInfo = function() return nil end
PlaySound = function() end
SOUNDKIT = setmetatable({}, { __index = function(_, k) return 1 end })
BackdropTemplateMixin = {}
FONT_COLOR_CODE_CLOSE = "|r"
NORMAL_FONT_COLOR = CreateColor(1, 0.82, 0)
HIGHLIGHT_FONT_COLOR = CreateColor(1, 1, 1)
GRAY_FONT_COLOR = CreateColor(0.5, 0.5, 0.5)
RED_FONT_COLOR = CreateColor(1, 0.1, 0.1)
GREEN_FONT_COLOR = CreateColor(0.1, 1, 0.1)

WOW_PROJECT_MAINLINE, WOW_PROJECT_CLASSIC, WOW_PROJECT_BURNING_CRUSADE_CLASSIC = 1, 2, 5
if client == "forever" then
    WOW_PROJECT_CAMELOT = 21; WOW_PROJECT_ID = 21
    GetBuildInfo = function() return "1.60.1", "70938", "Nov 1 2026", 16001 end
elseif client == "tbc" then
    WOW_PROJECT_ID = 5
    GetBuildInfo = function() return "2.5.5", "60000", "Nov 1 2026", 20505 end
elseif client == "classic" then
    WOW_PROJECT_ID = 2
    GetBuildInfo = function() return "1.15.8", "60000", "Nov 1 2026", 11508 end
else
    WOW_PROJECT_ID = 1
    GetBuildInfo = function() return "12.0.5", "60000", "Nov 1 2026", 120005 end
end
C_Texture = { GetAtlasInfo = function(name) if client == "forever" then return { width = 64, height = 64, file = name, leftTexCoord = 0, rightTexCoord = 1, topTexCoord = 0, bottomTexCoord = 1, tilesHorizontally = false, tilesVertically = false } end end }

local NIL_GLOBALS = {}
for line in io.lines(root .. "/" .. tocName) do
    local list = line:match("^## SavedVariables[^:]*:%s*(.-)%s*$")
    if list then for name in list:gmatch("[^,%s]+") do NIL_GLOBALS[name] = true end end
end
setmetatable(_G, { __index = function(t, k)
    if type(k) ~= "string" or NIL_GLOBALS[k] then return nil end
    local v = stubNamespace(k); rawset(t, k, v); return v
end })

-- The map mode's templates exist from the start, as the game's do.
if mode == "mappin" then rawset(C_XMLUtil, "GetTemplateInfo", function() return {} end) end

-- ── load the toc ──────────────────────────────────────────────────────────
local addonName, SM = "StoryMode", {}
local function loadLua(rel)
    local path = root .. "/" .. rel:gsub("\\", "/")
    local chunk, err = loadfile(path)
    if not chunk then error("load " .. rel .. ": " .. err) end
    local ok, e = xpcall(chunk, debug.traceback, addonName, SM)
    if not ok then error("run " .. rel .. ": " .. e) end
end
local function loadXml(rel)
    local dir = rel:gsub("\\", "/"):match("^(.*)/") or ""
    local f = assert(io.open(root .. "/" .. rel:gsub("\\", "/")))
    local text = f:read("a"); f:close()
    for file in text:gmatch('<Script%s+file="([^"]+)"') do loadLua(dir .. "/" .. file) end
    for file in text:gmatch('<Include%s+file="([^"]+)"') do loadXml(dir .. "/" .. file) end
end
for line in io.lines(root .. "/" .. tocName) do
    line = line:gsub("\r", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if line ~= "" and not line:match("^#") then
        if line:match("%.lua$") then loadLua(line) elseif line:match("%.xml$") then loadXml(line) end
    end
end
-- A second addon after Story Mode (a voice pack): EXTRA_TOC=<path to its toc>.
local extraToc = os.getenv("EXTRA_TOC")
if extraToc then
    local dir = extraToc:match("^(.*)/[^/]+$")
    local name = dir:match("([^/]+)$")
    for line in io.lines(extraToc) do
        line = line:gsub("\r", ""):gsub("^%s+", ""):gsub("%s+$", "")
        if line ~= "" and not line:match("^#") and line:match("%.lua$") then
            local chunk = assert(loadfile(dir .. "/" .. line:gsub("\\", "/")))
            chunk(name, {})
        end
    end
end
rec("== loaded")

-- ── startup events ────────────────────────────────────────────────────────
local function fire(event, ...)
    for _, v in ipairs(ALL_OBJECTS) do
        if rawget(v, "__events") and v.__events[event] and v.__scripts.OnEvent then
            v.__scripts.OnEvent(v, event, ...)
        end
    end
end
fire("ADDON_LOADED", addonName)
fire("PLAYER_LOGIN")
flush()
rec("== started")

-- ── drive the Progress tab ────────────────────────────────────────────────
local function click(o, script, ...)
    local fn = o and o.__scripts and o.__scripts[script or "OnClick"]
    if fn then fn(o, ...) end
    flush()
end








if mode == "mappin" then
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
end
if mode == "search" then
    local function out(s) io.stdout:write(s .. "\n") end
    local names = {}
    for line in io.lines(root .. "/Data/Forever/ForeverQuestInstances.lua") do
        local area, name = line:match("= (%d+),%s*%-%-%s*(.+)$")
        if area then names[tonumber(area)] = name end
    end
    rawset(C_Map, "GetAreaInfo", function(area) return names[area] or "" end)
    SM.ShowStoryModeFrame(); flush()
    local box
    for _, o in ipairs(ALL_OBJECTS) do
        if rawget(o, "__kind") == "EditBox" and rawget(o, "__template") == "SearchBoxTemplate" then box = o end
    end
    if not box then
        for _, o in ipairs(ALL_OBJECTS) do if rawget(o, "__kind") == "EditBox" then box = o end end
    end
    out("search box: " .. tostring(box ~= nil))
    for query in (os.getenv("QUERIES") or ""):gmatch("[^;]+") do
        box.__text = query
        box.__scripts.OnTextChanged(box, true); flush()
        local found = {}
        for _, d in ipairs(SM.GetAllQuestlines()) do
            local q, ci = SM.GetStorySearchQuest(d)
            local nameHit = ((d.title or "") .. " " .. (d.zone or "")):lower():find(query:lower(), 1, true)
            if q then
                found[#found + 1] = ("%s -> %s (chapter %d)"):format(d.title, q.displayName or q.name, ci)
            elseif nameHit then
                found[#found + 1] = d.title .. " (by name)"
            end
        end
        out(("%q: %d"):format(query, #found))
        for _, f in ipairs(found) do out("  " .. f) end
    end
    os.exit(0)
end
if mode == "narrator" then
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
    rawset(C_CreatureInfo, "GetRaceInfo", function(id) if id == 5 then return { raceName = "Undead", clientFileString = "Scourge" } end end)
    MALE, FEMALE = "Male", "Female"
    local played, spoken = 0, 0
    PlaySoundFile = function() played = played + 1; return true, played end
    StopSound = function() end
    rawset(C_VoiceChat, "SpeakText", function() spoken = spoken + 1 end)
    local function out(s) io.stdout:write(s .. "\n") end
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
    local function read()
        SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
        local button = SM.DetailUI.sJournalEntries[1].voice
        local tipStart = #trace
        button.__scripts.OnEnter(button)
        local tip
        for i = tipStart + 1, #trace do tip = tip or trace[i]:match(':SetText%("(Voice: [^"]*)"') end
        played, spoken = 0, 0
        button.__scripts.OnClick(button, "LeftButton"); flush()
        return ("%d recordings, %d text-to-speech | tooltip %s"):format(played, spoken, tostring(tip))
    end
    local choices = {}
    for _, c in ipairs(SM.GetRecordedVoiceChoices()) do choices[#choices + 1] = c.value .. "=" .. c.text .. " [" .. c.short .. "]" end
    out("choices: " .. table.concat(choices, ", "))
    for _, choice in ipairs({ "character", "Scourge_male", "off" }) do
        SM.SetRecordedVoiceChoice(choice)
        out(("%-13s -> %s"):format(choice, read()))
    end
    SM.SetRecordedVoiceChoice("character")
    -- the start page's box
    SM.UpdateStoryDetail(nil); flush()
    SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
    SM.SetRecordedVoiceChoice("Scourge_male")
    SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
    local boxes = {}
    for _, o in ipairs(ALL_OBJECTS) do
        if o.__kind == "FontString" and (o.__text == "Your character" or o.__text == "Undead") then boxes[#boxes + 1] = o.__text end
    end
    out("start page box texts seen: " .. table.concat(boxes, ", "))
    os.exit(0)
end
if mode == "absvol" then
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
    local during = {}
    PlaySoundFile = function() during[#during + 1] = CVARS.Sound_DialogVolume; return true, 1 end
    StopSound = function() end
    local tts = {}
    rawset(C_VoiceChat, "SpeakText", function(_, _, _, volume) tts[#tts + 1] = volume end)
    rawset(C_TTSSettings, "GetSpeechVolume", function() return 55 end)
    CVARS.Sound_DialogVolume = "0.6"
    local function out(s) io.stdout:write(s .. "\n") end
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
    SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
    local button = SM.DetailUI.sJournalEntries[1].voice
    for _, volume in ipairs({ 1, 0.5 }) do
        SM.SetJournalVolume(volume); during, tts = {}, {}
        button.__scripts.OnClick(button, "LeftButton"); flush()
        out(("Volume %d%%, game Dialog 0.6: Dialog while a recording plays %s, after %s | text-to-speech volume %s (game speech volume 55)")
            :format(volume * 100, tostring(during[1]), CVARS.Sound_DialogVolume, tostring(tts[1])))
    end
    os.exit(0)
end
if mode == "pageturn" then
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
    PlaySoundFile = function() return true, 1 end
    StopSound = function() end
    local turns, sounds = 0, {}
    PlaySound = function(id) sounds[#sounds + 1] = tostring(id) end
    SOUNDKIT = setmetatable({ IG_ABILITY_PAGE_TURN = 12345 }, { __index = function() return 1 end })
    -- paragraphs tall enough that the journal runs to several pages
    methods.GetStringHeight = function() return 180 end
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
    SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
    local entries = SM.DetailUI.sJournalEntries
    local button
    for _, e in ipairs(entries) do if e.voice and e.voice.__shown then button = e.voice break end end
    io.stderr:write("journal layer: " .. tostring(SM.ForeverWindow.GetJournalLayer and SM.ForeverWindow.GetJournalLayer() and "yes" or "no")
        .. ", paging template known: " .. tostring(C_XMLUtil.GetTemplateInfo("PagingControlsHorizontalTemplate")) .. "\n")
    sounds = {}
    -- the page shown before and after each line of the reading
    local pageTexts = {}
    button.__scripts.OnClick(button, "LeftButton")
    flush()
    local pageTurns = 0
    for _, id in ipairs(sounds) do if id == "12345" then pageTurns = pageTurns + 1 end end
    local setPages = 0
    for _, l in ipairs(trace) do if l:match("%.UpdateControls%(") then setPages = setPages + 1 end end
    io.stdout:write(("page-turn sounds during the reading: %d (pager updates in the trace: %d)\n"):format(pageTurns, setPages))
    os.exit(0)
end
if mode == "challenges" then
    local function out(s) io.stdout:write(s .. "\n") end
    local legacyData = os.getenv("LEGACY_LUA")
    if not legacyData then out("challenges: set LEGACY_LUA to the Legacy achievements file"); os.exit(1) end
    dofile(legacyData)
    local earned = {}
    for id in (os.getenv("EARNED") or ""):gmatch("%d+") do earned[tonumber(id)] = true end
    GetAchievementCategory = function(id) return LEGACY_CAT_OF[id] end
    GetCategoryNumAchievements = function(cat) return LEGACY_CATS[cat] and #LEGACY_CATS[cat] or 0 end
    GetAchievementInfo = function(a, b)
        local id = b and LEGACY_CATS[a] and LEGACY_CATS[a][b] or a
        local done = earned[id] or false
        return id, LEGACY_NAMES[id] or ("Achievement " .. id), 0, done, done and 11 or nil, done and 29 or nil, done and 26 or nil,
            "Reach something.", 0x10020400, 136247, "Earn 1 Legacy Point.", false, done
    end
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return false end)
    for story in (os.getenv("STORIES") or ""):gmatch("[^;]+") do
        local data
        for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == story then data = d end end
        if not data then out(story .. ": not listed") else
            SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("progress"); SM.LayoutDetailTab(); flush()
            for i, ch in ipairs(SM.GetAllChapters(data)) do
                SM.SetProgressSelectedChapter(i); SM.LayoutSelectedChapter(); flush()
                local names = {}
                for _, o in ipairs(ALL_OBJECTS) do
                    local id = rawget(o, "challengeID")
                    if id and o.__shown then names[#names + 1] = LEGACY_NAMES[id] .. (earned[id] and " (earned)" or "") end
                end
                out(("  %s / %s: %s"):format(story, ch.chapter, #names > 0 and table.concat(names, ", ") or "-"))
            end
        end
    end
    os.exit(0)
end
if mode == "dialogoff" then
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
    local function out(s) io.stdout:write(s .. "\n") end
    local played, stopped, spoken = {}, 0, {}
    PlaySoundFile = function(file, channel)
        if CVARS.Sound_EnableDialog == "0" then return false end
        played[#played + 1] = file:match("_(%d+)%.mp3$"); return true, #played
    end
    StopSound = function() stopped = stopped + 1 end
    rawset(C_VoiceChat, "SpeakText", function(_, text) spoken[#spoken + 1] = text end)
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == "The Shady Rest Inn" then data = d end end
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
    SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
    local button = SM.DetailUI.sJournalEntries[1].voice
    CVARS.Sound_EnableDialog = os.getenv("OFF_AT_START") and "0" or "1"
    button.__scripts.OnClick(button, "LeftButton"); flushOnce()
    if os.getenv("BETWEEN") then flushOnce() end
    out("playing: clips " .. table.concat(played, ","))
    CVARS.Sound_EnableDialog = "0"          -- Spoken mutes Dialog for its quest voice
    for _ = 1, 20 do flushOnce() end
    out("dialog off: clips " .. table.concat(played, ",") .. " | stopped " .. stopped .. " | text-to-speech lines " .. #spoken)
    CVARS.Sound_EnableDialog = "1"          -- Spoken's line ends
    flush()
    out("dialog back, reading done: clips " .. table.concat(played, ",") .. " | text-to-speech lines " .. #spoken)
    os.exit(0)
end
-- How text to speech splits every journal line in every client language
-- into sentences: counts, the oddest pieces (short, or starting with a
-- closing mark), and SAMPLE=n lines' splits per language.
if mode == "sentences" then
    local function out(s) io.stdout:write(s .. "\n") end
    local samples = tonumber(os.getenv("SAMPLE") or "0")
    for _, loc in ipairs({ "enUS", "deDE", "esES", "esMX", "frFR", "itIT", "koKR", "ptBR", "ruRU", "zhCN", "zhTW" }) do
        local lines, pieces, odd, shown = 0, 0, {}, 0
        for row in io.lines(root .. "/Locales/" .. loc .. ".lua") do
            local value = row:match('^L%[".-"%]%s*=%s*"(.*)"$')
            if value and value:find("\\n\\n", 1, true) and not row:find('^L%["Release Notes') then
                value = value:gsub('\\"', '"'):gsub("\\n", "\n")
                for line in value:gmatch("[^\n]+") do
                    local parts = SM.SplitJournalSentences(line)
                    lines, pieces = lines + 1, pieces + #parts
                    for _, part in ipairs(parts) do
                        local opensWithCloser = false
                        for _, c in ipairs({ ")", "]", "\"", "'", "»", "」", "』", "）", "”", "’", "“" }) do
                            if part:sub(1, #c) == c then opensWithCloser = true end
                        end
                        if #part < 4 or opensWithCloser then odd[#odd + 1] = part end
                    end
                    if shown < samples and #parts > 2 then
                        shown = shown + 1
                        out(loc .. " | " .. table.concat(parts, " | "))
                    end
                end
            end
        end
        out(("%s: %d lines, %d sentences, %d odd%s"):format(loc, lines, pieces, #odd,
            #odd > 0 and (": " .. table.concat(odd, " / ", 1, math.min(#odd, 8))) or ""))
    end
    os.exit(0)
end
-- The minimap button's middle-click stops a text-to-speech reading and, the
-- next time, carries on from the sentence it stopped in.
if mode == "midclick" then
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
    local function out(s) io.stdout:write(s .. "\n") end
    local spoken, stops, utterance = {}, 0, 0
    rawset(C_VoiceChat, "SpeakText", function(_, text) spoken[#spoken + 1] = text end)
    rawset(C_VoiceChat, "StopSpeakingText", function() stops = stops + 1 end)
    -- A line's give-up timer (10 seconds and more) would end the reading
    -- here, where every timer runs at the next flush.
    local after = C_Timer.After
    C_Timer.After = function(delay, fn) if delay < 5 then after(delay, fn) end end
    SM.SetJournalNarration(false)
    local function lineEnds()
        utterance = utterance + 1
        fire("VOICE_CHAT_TTS_PLAYBACK_STARTED", utterance)
        fire("VOICE_CHAT_TTS_PLAYBACK_FINISHED", utterance)
        flushOnce()
    end
    local function last() return (spoken[#spoken] or ""):sub(1, 40) end
    local minimap = _G.StoryModeMinimapButton
    local function tooltipLine()
        local start = #trace
        minimap.__scripts.OnEnter(minimap)
        for i = start + 1, #trace do
            local line = trace[i]:match('"(Middle%-click[^"]*)"')
            if line then return line end
        end
        return "none"
    end
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
    SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
    local button = SM.DetailUI.sJournalEntries[1].voice
    out("before any reading: tooltip " .. tooltipLine())
    button.__scripts.OnClick(button, "LeftButton"); flushOnce()
    lineEnds()
    out(("reading, sentence %d: %s | tooltip %s"):format(#spoken, last(), tooltipLine()))
    local atStop = #spoken
    minimap.__scripts.OnClick(minimap, "MiddleButton"); flush()
    out(("middle-click: stops %d, sentences %d, toggle %s | tooltip %s"):format(stops, #spoken, tostring(SM.GetJournalReadingToggle()), tooltipLine()))
    minimap.__scripts.OnClick(minimap, "MiddleButton"); flushOnce()
    out(("middle-click again: sentence %d is sentence %d again: %s | toggle %s"):format(#spoken, atStop,
        tostring(spoken[#spoken] == spoken[atStop]), tostring(SM.GetJournalReadingToggle())))
    for _ = 1, 200 do
        if not SM.JournalReading.segments then break end
        lineEnds()
    end
    out(("read to the end: %d sentences, toggle %s | tooltip %s"):format(#spoken, tostring(SM.GetJournalReadingToggle()), tooltipLine()))
    button.__scripts.OnClick(button, "LeftButton"); flushOnce()
    button.__scripts.OnClick(button, "LeftButton")
    out("stopped by the speaker: toggle " .. tostring(SM.GetJournalReadingToggle()))
    SM.SetJournalTextToSpeech(false)
    out("Text to speech off: toggle " .. tostring(SM.GetJournalReadingToggle()) .. " | tooltip " .. tooltipLine())
    os.exit(0)
end
if mode == "fade" then
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
    PlaySoundFile = function() return true, 1 end
    StopSound = function() end
    local function out(s) io.stdout:write(s .. "\n") end
    local function m() return ("%.2f"):format(tonumber(CVARS.Sound_MusicVolume)) end
    local function tick(dt)
        for _, o in ipairs(ALL_OBJECTS) do
            local f = o.__scripts and o.__scripts.OnUpdate
            if f then f(o, dt) end
        end
    end
    local function trace(seconds)
        local t = {}
        for _ = 1, math.floor(seconds / 0.1 + 0.5) do tick(0.1); t[#t + 1] = m() end
        return table.concat(t, " ")
    end
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
    SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
    local button = SM.DetailUI.sJournalEntries[1].voice
    out("music before: " .. m())
    button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
    out("reading starts, music at once: " .. m())
    out("fade down (0.1s steps): " .. trace(0.8))
    flush()
    out("reading ends, music at once: " .. m() .. ", dialog " .. CVARS.Sound_DialogVolume)
    out("fade up: " .. trace(1.4))
    out("after: music " .. CVARS.Sound_MusicVolume .. ", ambience " .. CVARS.Sound_AmbienceVolume .. ", sfx " .. CVARS.Sound_SFXVolume .. ", notes " .. tostring(StoryModeDB.loweredVolumes))
    -- a new reading while it fades back up turns round, down to the player's level's share
    button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce(); trace(0.8)
    button.__scripts.OnClick(button, "LeftButton")   -- stop
    out("stopped, half way up: " .. trace(0.5))
    button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
    out("read again, turns round: " .. trace(0.8))
    -- the player moves the music mid-fade: theirs
    button.__scripts.OnClick(button, "LeftButton"); trace(0.3)
    CVARS.Sound_MusicVolume = "0.7"
    out("player set 0.7 mid-fade: " .. trace(1.2) .. " | ambience " .. CVARS.Sound_AmbienceVolume)
    -- logout mid-fade puts everything back at once
    CVARS.Sound_MusicVolume = "1"
    button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce(); trace(0.8)
    button.__scripts.OnClick(button, "LeftButton"); trace(0.3)
    fire("PLAYER_LOGOUT")
    out("logout mid-fade: music " .. CVARS.Sound_MusicVolume .. ", ambience " .. CVARS.Sound_AmbienceVolume .. ", sfx " .. CVARS.Sound_SFXVolume .. ", notes " .. tostring(StoryModeDB.loweredVolumes))
    out("after logout: " .. trace(0.5))
    os.exit(0)
end
if mode == "others" then
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
    PlaySoundFile = function() return true, 1 end
    StopSound = function() end
    local function out(s) io.stdout:write(s .. "\n") end
    local function vols() return ("music %s, ambience %s, sfx %s, dialog %s"):format(CVARS.Sound_MusicVolume, CVARS.Sound_AmbienceVolume, CVARS.Sound_SFXVolume, CVARS.Sound_DialogVolume) end
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
    SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
    local button = SM.DetailUI.sJournalEntries[1].voice
    out("before:          " .. vols())
    button.__scripts.OnClick(button, "LeftButton")
    out("reading starts:  " .. vols())
    flushOnce(); flushOnce()
    out("while reading:   " .. vols())
    flush()
    out("after reading:   " .. vols())
    -- switched off mid-reading, the other sounds come back at once
    button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
    SM.SetJournalLowerOthers(false)
    out("turned off now:  " .. vols())
    flush()
    -- off: nothing changes
    button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
    out("off, reading:    " .. vols())
    flush(); SM.SetJournalLowerOthers(true)
    -- logout mid-reading puts them back
    button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
    fire("PLAYER_LOGOUT")
    out("logout mid-read: " .. vols())
    button.__scripts.OnClick(button, "LeftButton"); flush()
    -- leftovers from a crash: the new list and the older Dialog-only one
    CVARS.Sound_MusicVolume = "0.3"; CVARS.Sound_DialogVolume = "0.4"
    StoryModeDB.loweredVolumes = { Sound_MusicVolume = { original = 1, applied = 0.3 } }
    StoryModeDB.loweredDialogVolume = { original = 0.8, applied = 0.4 }
    fire("PLAYER_LOGIN")
    out("leftovers:       " .. vols() .. " | notes left " .. tostring(StoryModeDB.loweredVolumes) .. ", " .. tostring(StoryModeDB.loweredDialogVolume))
    os.exit(0)
end
if mode == "letterdone" then
    local function out(s) io.stdout:write(s .. "\n") end
    local spoken, utter = {}, 0
    rawset(C_VoiceChat, "SpeakText", function(_, text)
        spoken[#spoken + 1] = text; utter = utter + 1
        fire("VOICE_CHAT_TTS_PLAYBACK_STARTED", utter); fire("VOICE_CHAT_TTS_PLAYBACK_FINISHED", utter)
    end)
    local played = {}
    PlaySoundFile = function(f) played[#played + 1] = f:match("([^\\]+\\[^\\]+)$"); return true, #played end
    StopSound = function() end
    local allDone = os.getenv("ALL_DONE") == "1"
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return allDone end)
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    local function greeting()
        SM.UpdateStoryDetail(nil); flush()
        SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
        SM.ForeverWindow.ShowStartPage(true); flush()
        for _, o in ipairs(ALL_OBJECTS) do
            local j = rawget(o, "journal")
            if j and j[1] and rawget(j[1], "chapter") then return j[1].title, o end
        end
    end
    out("all stories finished: " .. tostring(SM.AreAllStoriesFinished()))
    out("start page greeting: " .. tostring((greeting())))
    for _, cmd in ipairs({ "letter done", "letter first", "letter auto" }) do
        SlashCmdList["STORYMODE"](cmd); flush()
        local g, speaker = greeting()
        out(("/sm %s: greeting %s"):format(cmd, tostring(g)))
        if cmd == "letter done" then
            spoken, played = {}, {}
            speaker.__scripts.OnClick(speaker, "LeftButton"); flush()
            out(("  %d recordings (%s), %d text-to-speech lines"):format(#played, table.concat(played, " "), #spoken))
        end
    end
    os.exit(0)
end
if mode == "letter" then
    local function out(s) io.stdout:write(s .. "\n") end
    local spoken, stops, utter, hold = {}, 0, 0, false
    rawset(C_VoiceChat, "SpeakText", function(_, text)
        spoken[#spoken + 1] = text
        utter = utter + 1
        if not hold then fire("VOICE_CHAT_TTS_PLAYBACK_STARTED", utter); fire("VOICE_CHAT_TTS_PLAYBACK_FINISHED", utter) end
    end)
    rawset(C_VoiceChat, "StopSpeakingText", function() stops = stops + 1 end)
    local played = {}
    PlaySoundFile = function(f) played[#played + 1] = f; return true, #played end
    StopSound = function() stops = stops + 1 end
    local function startPage()
        SM.UpdateStoryDetail(nil); flush()
        SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
        SM.ForeverWindow.ShowStartPage(true); flush()
    end
    local function speaker()
        for _, o in ipairs(ALL_OBJECTS) do
            local j = rawget(o, "journal")
            if j and j[1] and j[1].recap and j[1].recap:find("^First page") then return o end
        end
    end
    local function rowOf(label)
        for _, o in ipairs(ALL_OBJECTS) do
            if o.__text == label and o.__kind == "FontString" and o.__parent and rawget(o.__parent, "def") then return o.__parent end
        end
    end
    startPage()
    local b = speaker()
    out("speaker: " .. (b and (b.__shown and "shown" or "hidden") or "none"))
    b.__scripts.OnClick(b, "LeftButton"); flush()
    out(("played %d recordings:"):format(#played))
    for i, f in ipairs(played) do out("  " .. f) end
    out(("read %d lines:"):format(#spoken))
    for i, t in ipairs(spoken) do out(("  %d. %s"):format(i, t:sub(1, 70))) end
    -- turning to the settings page keeps reading; closing the start page stops it
    spoken, played, hold = {}, {}, true
    if os.getenv("EXTRA_TOC") then SM.SetJournalTextToSpeech(true) end
    b.__scripts.OnClick(b, "LeftButton"); flushOnce()
    out("reading: " .. tostring(spoken[1]) .. ", stops so far " .. stops .. ", keepReading " .. tostring(b.keepReading and b.keepReading()))
    local first, home = b.__parent, b.__parent.__parent
    b.__shown = false; b.__scripts.OnHide(b)
    out("settings page: stops " .. stops)
    home.__shown = false; home.__scripts.OnHide(home)
    out("start page closed: stops " .. stops)
    home.__shown, b.__shown = true, true
    -- Narration off (the row) hides it, on shows it; text to speech off hides it
    hold = false
    local narration = rowOf("Narration")
    narration.__scripts.OnClick(narration); flush()
    out("narration off: " .. (b.__shown and "shown" or "hidden"))
    narration.__scripts.OnClick(narration); flush()
    out("narration on: " .. (b.__shown and "shown" or "hidden"))
    SM.SetJournalTextToSpeech(false); startPage()
    out("text to speech off: " .. (b.__shown and "shown" or "hidden"))
    os.exit(0)
end
if mode == "sections" then
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
    rawset(C_TTSSettings, "GetSpeechVolume", function() return 100 end)
    local played, ttsVolumes, dialogDuring, musicDuring = 0, {}, {}, {}
    PlaySoundFile = function() played = played + 1; dialogDuring[#dialogDuring + 1] = CVARS.Sound_DialogVolume; musicDuring[#musicDuring + 1] = CVARS.Sound_MusicVolume; return true, played end
    StopSound = function() end
    rawset(C_VoiceChat, "SpeakText", function(_, _, _, volume) ttsVolumes[#ttsVolumes + 1] = volume; musicDuring[#musicDuring + 1] = CVARS.Sound_MusicVolume end)
    local function out(s) io.stdout:write(s .. "\n") end
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
    local N, S = SM.JOURNAL_NARRATION, SM.JOURNAL_SPEECH
    local function startPage()
        SM.UpdateStoryDetail(nil); flush()
        SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
    end
    local function rows()
        local list = {}
        for _, o in ipairs(ALL_OBJECTS) do if rawget(o, "def") then list[#list + 1] = o end end
        return list
    end
    local function describe()
        local parts, h = {}, nil
        for _, row in ipairs(rows()) do
            if row.__shown then
                local level = row.def.indent or 0
                parts[#parts + 1] = string.rep("  ", level) .. (level > 0 and "└ " or "") .. SM.L[row.def.label]
                h = row.__h
            end
        end
        return table.concat(parts, " | ") .. ("   [%d rows, row height %s]"):format(#parts, tostring(h))
    end
    local function rowAt(n)
        local i = 0
        for _, row in ipairs(rows()) do if row.__shown then i = i + 1; if i == n then return row end end end
    end
    local function speakers()
        SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
        local entry = SM.DetailUI.sJournalEntries[1]
        local shown = entry and entry.voice and entry.voice.__shown or false
        played, ttsVolumes, dialogDuring, musicDuring = 0, {}, {}, {}
        if shown then entry.voice.__scripts.OnClick(entry.voice, "LeftButton"); flush() end
        return ("speakers %s, %d recordings, %d tts lines"):format(shown and "shown" or "hidden", played, #ttsVolumes), entry and entry.voice
    end
    startPage()
    out("start page:      " .. describe())
    out("journal:         " .. (speakers()))
    if SM.HasVoicePacks() then
        -- each section's switch
        SM.SetJournalTextToSpeech(false)
        startPage(); out("tts off:         " .. describe()); out("journal:         " .. (speakers()))
        SM.SetJournalTextToSpeech(true); SM.SetJournalNarration(false)
        startPage(); out("narration off:   " .. describe()); out("journal:         " .. (speakers()))
        SM.SetJournalNarration(true)
        -- volumes: Narration 50% on the Dialog channel, Text to speech 30%
        SM.SetJournalVolume(N, 0.5); SM.SetJournalVolume(S, 0.3)
        speakers()
        out(("volumes:         dialog while recordings play %s, tts volumes %s, dialog after %s"):format(dialogDuring[1], table.concat(ttsVolumes, ","), CVARS.Sound_DialogVolume))
        SM.SetJournalVolume(N, 1); SM.SetJournalVolume(S, 1)
        -- Turn other sounds down: a reading with recordings follows Narration's
        SM.SetJournalLowerOthers(N, false); SM.SetJournalLowerOthers(S, true)
        local function musicWhileReading()
            SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
            local b = SM.DetailUI.sJournalEntries[1].voice
            b.__scripts.OnClick(b, "LeftButton"); flushOnce(); flushOnce()
            for _ = 1, 10 do
                for _, o in ipairs(ALL_OBJECTS) do
                    local f = o.__scripts and o.__scripts.OnUpdate
                    if f then f(o, 0.1) end
                end
            end
            local m = CVARS.Sound_MusicVolume
            b.__scripts.OnClick(b, "LeftButton"); flush()
            return m .. " (after " .. CVARS.Sound_MusicVolume .. ")"
        end
        out("lower: N off S on, narration reading -> music while reading " .. musicWhileReading())
        SM.SetJournalLowerOthers(N, true); SM.SetJournalLowerOthers(S, false)
        out("lower: N on S off, narration reading -> music while reading " .. musicWhileReading())
        SM.SetJournalLowerOthers(S, true)
        -- Stop on leaving: Narration's for a reading with recordings
        for _, case in ipairs({ { true, false }, { false, true } }) do
            SM.SetJournalStopOnLeaving(N, case[1]); SM.SetJournalStopOnLeaving(S, case[2])
            SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
            local button = SM.DetailUI.sJournalEntries[1].voice
            played = 0
            button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
            local before = played
            button.__shown = false; button.__scripts.OnHide(button); flush()
            out(("stop on leaving N %s S %s: %d clip(s) before leaving, %d in all"):format(tostring(case[1]), tostring(case[2]), before, played))
            button.__shown = true
            if played > before then button.__scripts.OnClick(button, "LeftButton"); flush() end
        end
        SM.SetJournalStopOnLeaving(N, true); SM.SetJournalStopOnLeaving(S, true)
    else
        SM.SetJournalVolume(S, 0.3)
        speakers(); out("tts volume 30%:  tts volumes " .. table.concat(ttsVolumes, ","))
        SM.SetJournalVolume(S, 1)
        startPage()
        local tts = rowAt(3)
        tts.__scripts.OnClick(tts); flush()
        out("tts clicked off: " .. describe())
        out("journal:         " .. (speakers()))
        startPage(); tts.__scripts.OnClick(tts); flush()
    end
    -- the speaker's right-click menu
    local menu = {}
    local function node(prefix)
        return setmetatable({}, { __index = function(_, k) return function(_, text) menu[#menu + 1] = prefix .. k .. ":" .. tostring(text); return node(prefix .. "  ") end end })
    end
    rawset(MenuUtil, "CreateContextMenu", function(owner, build) build(owner, node("")) end)
    local _, button = speakers(); button.__scripts.OnClick(button, "LeftButton"); flush()
    button.__scripts.OnClick(button, "RightButton")
    local kept = {}
    for _, m in ipairs(menu) do if not m:match("^%s+%s+CreateRadio") or m:match("Automatic") or m:match("Character") or m:match("Undead") then kept[#kept + 1] = m end end
    out("menu:\n  " .. table.concat(kept, "\n  "))
    -- the old single switch, off, turns both off
    StoryModeDB.journalReadAloudOff = true
    StoryModeDB.journalNarrationOff, StoryModeDB.journalTextToSpeechOff = nil, nil
    SM.ApplySavedVariableDefaults()
    out(("migration: narration %s, tts %s, old key %s"):format(tostring(SM.GetJournalNarration()), tostring(SM.GetJournalTextToSpeech()), tostring(StoryModeDB.journalReadAloudOff)))
    os.exit(0)
end

if mode == "scrollreset" then
    local function out(t) io.stdout:write(t .. "\n") end
    local scroll = SM.DetailUI.detailScroll
    rawset(scroll, "SetVerticalScroll", function(self, v) rawset(self, "__v", v) end)
    rawset(scroll, "GetVerticalScroll", function(self) return rawget(self, "__v") or 0 end)
    local all = SM.GetAllQuestlines()
    local a, b = all[1], all[2]
    SM.ShowStoryModeFrame(); flush()
    SM.UpdateStoryDetail(a); flush()
    scroll:SetVerticalScroll(300)
    SM.UpdateStoryDetail(a); flush()
    out("same story refreshed: " .. tostring(scroll:GetVerticalScroll()))
    SM.UpdateStoryDetail(b); flush()
    out("another story: " .. tostring(scroll:GetVerticalScroll()))
    scroll:SetVerticalScroll(300)
    SM.UpdateStoryDetail(nil); flush()
    out("start page: " .. tostring(scroll:GetVerticalScroll()))
    os.exit(0)
end
-- Whether a card offers its quest: a side quest without afterQuest always
-- does, any other once nothing locks it.
local function cardLock(data, ch, index)
    local q = ch.quests[index]
    if q.optional and not q.afterQuest then return nil end
    return SM.GetQuestLockReason(data, ch, index)
end
local function plainText(text)
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", ""))
end
if mode == "locks" then
    local function ids(s) local t = {} for d in (s or ""):gmatch("%d+") do t[tonumber(d)] = true end return t end
    local done, inLog = ids(os.getenv("DONE")), ids(os.getenv("INLOG"))
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function(id) return done[id] or false end)
    rawset(C_QuestLog, "GetLogIndexForQuestID", function(id) return inLog[id] and 1 or nil end)
    rawset(C_QuestLog, "GetInfo", function() return { isHidden = false, isTask = false } end)
    SM.InvalidateProgressCache(); SM.PrimeCompletionCaches()
    local only, track = os.getenv("CHAPTERS"), tonumber(os.getenv("TRACK") or "")
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == os.getenv("STORY") then data = d end end
    assert(data, "no story called " .. tostring(os.getenv("STORY")))
    local nextQuest = SM.FindNextQuest(data)
    io.stdout:write("next: " .. tostring(nextQuest and nextQuest.name) .. "\n")
    for _, ch in ipairs(SM.GetAllChapters(data)) do
        if not only or only:find(ch.chapter, 1, true) then
            io.stdout:write("  " .. ch.chapter .. "\n")
            for i, q in ipairs(ch.quests or {}) do
                if SM.IsQuestForPlayer(q) and not SM.ShouldHideQuest(q) then
                    local state = SM.IsQuestEntryInLog(q) and "IN LOG" or SM.IsQuestEntryComplete(q) and "DONE"
                        or plainText(cardLock(data, ch, i) or "open")
                    io.stdout:write(("    %s%s: %s\n"):format(q.name, q.optional and " (side quest)" or "", state))
                    if track and q.id == track then
                        local oldPrint = print
                        print = function(...) io.stdout:write("      Track Quest: " .. plainText(table.concat({ ... }, " ")) .. "\n") end
                        SM.PrintTrackResult("classic_guidance", q, data)
                        print = oldPrint
                    end
                end
            end
        end
    end
    os.exit(0)
end
if mode == "prereqcheck" then
    -- Plays the character's stories with the addon's own lock and next-quest
    -- code, against what the game wants done first (PREREQS, the file
    -- story-prerequisite-check.mjs writes; empty for none). STORY: only that
    -- one. Prints tab-separated lines: PROBLEM or LEAD, the kind, the quest,
    -- the quest it needs (alternatives joined by |, 0 for none), the text.
    local records = {}
    local raceKey = raceFile == "Skyborne" and "Skyborne" .. faction or raceFile
    local class = os.getenv("CLASS") or "MAGE"
    local function names(list, name) return list == "" or ("," .. list .. ","):find("," .. name .. ",", 1, true) ~= nil end
    if (os.getenv("PREREQS") or "") ~= "" then
        for line in io.lines(os.getenv("PREREQS")) do
            local id, needs, races, classes, name = line:match("^(%d+)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t(.*)$")
            local record = { name = name, needs = {}, forCharacter = names(races, raceKey) and names(classes, class) }
            for need in needs:gmatch("[^,]+") do
                local alternatives = {}
                for other in need:gmatch("%d+") do alternatives[#alternatives + 1] = tonumber(other) end
                record.needs[#record.needs + 1] = alternatives
            end
            records[tonumber(id)] = record
        end
    end
    local done, found = {}, {}
    SM.IsQuestFlaggedCompleted = function(id) return done[id] or false end
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", SM.IsQuestFlaggedCompleted)
    rawset(C_QuestLog, "GetLogIndexForQuestID", function() return nil end)
    GetQuestLogIndexByID = function() return 0 end
    -- Every profession and every secret, so their quests are checked too.
    SM.PlayerHasProfession = function() return true end
    SM.IsRevealed = function() return true end
    SM.IsItemStepFound = function(item) return found[item] or false end
    SM.InvalidateProgressCache()

    local function title(id) return ("%d %s"):format(id, records[id] and records[id].name or "?") end
    local function titles(list)
        local out = {}
        for _, id in ipairs(list) do out[#out + 1] = title(id) end
        return table.concat(out, " or ")
    end
    local checked = 0

    local function checkStory(data)
        -- The story's quests for the character, and each by every ID it goes by.
        local entries, byID, gates = {}, {}, {}
        for _, ch in ipairs(SM.GetAllChapters(data)) do
            for _, gate in ipairs(ch.prerequisites or {}) do if gate.id then gates[gate.id] = true end end
            for i, q in ipairs(ch.quests or {}) do
                if SM.IsQuestForPlayer(q) then
                    local e = { q = q, ch = ch, index = i, ids = {} }
                    for _, id in ipairs(SM.GetQuestIDs(q)) do e.ids[#e.ids + 1] = id end
                    if q.classicId then e.ids[#e.ids + 1] = q.classicId end
                    for _, id in ipairs(e.ids) do
                        byID[id] = byID[id] or {}
                        table.insert(byID[id], e)
                    end
                    entries[#entries + 1] = e
                end
            end
        end
        local function report(type, kind, e, needs, text)
            io.stdout:write(table.concat({ type, kind, tostring(e.q.id or 0), table.concat(needs, "|"),
                ("%s | %s | %s %s%s: %s"):format(data.title, e.ch.chapter, tostring(e.q.id or "-"), e.q.name, e.q.optional and " (side quest)" or "", text) }, "\t") .. "\n")
        end
        -- A quest the player is told to do first (guidanceQuest) is in hand.
        local function isGuided(q, id)
            local hints = q.guidanceQuests or (q.guidanceQuest and { q.guidanceQuest }) or {}
            for _, hint in ipairs(hints) do if hint.id == id then return true end end
            return false
        end

        -- Each entry's needs that the story can see to: those with a quest of
        -- the story for each way the character could meet them.
        for _, e in ipairs(entries) do
            e.needs = {}
            local record
            for _, id in ipairs(e.ids) do record = record or records[id] end
            if next(records) and not record and #e.ids > 0 then report("LEAD", "unknown", e, { 0 }, "Questie doesn't have it") end
            for _, need in ipairs(record and record.needs or {}) do
                local mine, inStory, guided = {}, 0, false
                for _, id in ipairs(need) do
                    if not records[id] or records[id].forCharacter then
                        mine[#mine + 1] = id
                        if byID[id] or gates[id] then inStory = inStory + 1 end
                        guided = guided or isGuided(e.q, id)
                    end
                end
                if #mine > 0 and not guided then
                    if inStory == #mine then
                        e.needs[#e.needs + 1] = mine
                    elseif inStory > 0 then
                        report("LEAD", "either", e, mine, "needs " .. titles(mine) .. ", and the story has only some of them")
                    else
                        report("LEAD", "missing", e, mine, "needs " .. titles(mine) .. ", which the story doesn't have")
                    end
                end
            end
            checked = checked + 1
        end

        local function isMet(need)
            for _, id in ipairs(need) do if done[id] then return true end end
            return false
        end
        local function firstUnmet(e)
            for _, need in ipairs(e.needs) do if not isMet(need) then return need end end
        end
        local function finish(e)
            e.done = true
            for _, id in ipairs(e.ids) do done[id] = true end
            if e.q.item then found[e.q.item] = true end
        end
        local function startOver(avoid)
            done, found = {}, {}
            -- A chapter's prerequisites from outside the story are done.
            for id in pairs(gates) do done[id] = (not avoid[id] and not byID[id]) or nil end
            for _, e in ipairs(entries) do
                e.done, e.avoided = false, false
                for _, id in ipairs(e.ids) do if avoid[id] then e.avoided = true end end
            end
            SM.InvalidateProgressCache()
        end
        local function isOpen(e)
            return not SM.ShouldHideQuest(e.q) and cardLock(data, e.ch, e.index) == nil
        end

        -- early: a player who never does what a quest needs, but every other
        -- quest the cards offer and the game allows, mustn't see its card
        -- open. One playthrough serves every quest with the same need, and
        -- keeps off the branch that would hide the quest or what it needs
        -- (hideIf): Valley of Bones is one clan's path or the other's.
        local function addHiders(hiders, q)
            for _, id in ipairs(type(q.hideIf) == "table" and q.hideIf or { q.hideIf }) do hiders[#hiders + 1] = id end
        end
        local playthroughs, order = {}, {}
        for _, e in ipairs(entries) do
            for _, need in ipairs(e.needs) do
                local hiders = {}
                addHiders(hiders, e.q)
                for _, id in ipairs(need) do
                    for _, other in ipairs(byID[id] or {}) do addHiders(hiders, other.q) end
                end
                table.sort(hiders)
                local key = table.concat(need, "|") .. "/" .. table.concat(hiders, "|")
                if not playthroughs[key] then
                    playthroughs[key] = { need = need, hiders = hiders }
                    order[#order + 1] = playthroughs[key]
                end
                table.insert(playthroughs[key], e)
            end
        end
        local function playThrough(avoid)
            startOver(avoid)
            repeat
                local moved = false
                for _, e in ipairs(entries) do
                    if not e.done and not e.avoided and not firstUnmet(e) and isOpen(e) then
                        finish(e)
                        moved = true
                    end
                end
            until not moved
        end
        for _, play in ipairs(order) do
            local avoid = {}
            for _, id in ipairs(play.need) do avoid[id] = true end
            for _, id in ipairs(play.hiders) do avoid[id] = true end
            playThrough(avoid)
            for _, e in ipairs(play) do
                if isOpen(e) then report("PROBLEM", "early", e, play.need, "opens before " .. titles(play.need)) end
            end
        end

        -- never: with every quest done that can be, no card is left locked.
        playThrough({})
        for _, e in ipairs(entries) do
            if not SM.IsQuestEntryComplete(e.q) and not SM.ShouldHideQuest(e.q) then
                local lock = cardLock(data, e.ch, e.index)
                report("PROBLEM", "never", e, firstUnmet(e) or { 0 }, lock and "never opens: " .. plainText(lock) or "can't be done in the story's order")
            end
        end

        -- next, stuck: do what the story says is next, start to finish.
        startOver({})
        local last
        for _ = 1, #entries + 1 do
            SM.InvalidateProgressCache()
            local q, _, ch = SM.FindNextQuest(data)
            if not q then break end
            local e
            for _, other in ipairs(entries) do if other.q == q then e = other end end
            -- A chapter's prerequisite comes as a quest of its own, though it
            -- may be one of the story's (Rig Wars, which only has to be in
            -- the log for The Transpolyporter).
            if not e and q._isPrerequisiteForChapter then e = byID[q.id] and byID[q.id][1] end
            if not e or e == last then
                report("PROBLEM", "stuck", e or { q = q, ch = ch }, { 0 }, "stays the next quest once done")
                break
            end
            last = e
            local lock, need = cardLock(data, e.ch, e.index), firstUnmet(e)
            if lock then
                report("PROBLEM", "next", e, need or { 0 }, "is next, but its card says: " .. plainText(lock))
            elseif need then
                report("PROBLEM", "next", e, need, "is next before " .. titles(need))
            end
            finish(e)
        end
    end

    for _, data in ipairs(SM.GetAllQuestlines()) do
        if (os.getenv("STORY") or "") == "" or data.title == os.getenv("STORY") then
            if SM.IsContentAvailableForClient(data) and not (data.class and data.class ~= class)
                and not (data.faction and data.faction ~= faction) and not (data.race and data.race ~= raceFile) then
                checkStory(data)
            end
        end
    end
    io.stdout:write("CHECKED " .. checked .. "\n")
    os.exit(0)
end
if mode == "finishcheck" then
    -- Replays a turn-in: DONE = quests already done, INLOG = quests in the
    -- log, TURNIN = the quest handed in. LAG=1: the game hasn't flagged it
    -- done (and still lists it) when the turn-in event's check runs.
    local function ids(s) local t = {} for d in (s or ""):gmatch("%d+") do t[tonumber(d)] = true end return t end
    local done, inLog = ids(os.getenv("DONE")), ids(os.getenv("INLOG"))
    local turnIn = tonumber(os.getenv("TURNIN"))
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function(id) return done[id] or false end)
    rawset(C_QuestLog, "GetLogIndexForQuestID", function(id) return inLog[id] and 1 or nil end)
    rawset(C_QuestLog, "GetInfo", function() return { isHidden = false, isTask = false } end)
    done[turnIn] = nil; inLog[turnIn] = true
    SM.InvalidateProgressCache(); SM.PrimeCompletionCaches()
    SM.ShowStoryBanner = function(h, t) io.stdout:write("BANNER: " .. tostring(h) .. " / " .. tostring(t) .. "\n") end
    SM.ShowStoryComplete = function(t) io.stdout:write("STORY COMPLETE: " .. tostring(t) .. "\n") end
    local function handIn() done[turnIn] = true; inLog[turnIn] = nil end
    if os.getenv("LAG") ~= "1" then handIn() end
    local story, quest = SM.FindQuestStory(turnIn)
    io.stdout:write("lookup: " .. tostring(story and story.title) .. " / " .. tostring(quest and quest.npc) .. "\n")
    if SM.NoteQuestTurnedIn then SM.NoteQuestTurnedIn(turnIn) end
    SM.CheckQuestCompletion(turnIn)
    flushOnce()
    if os.getenv("LAG") == "1" then handIn() end
    flush()
    if os.getenv("AFTER") then
        for _, e in ipairs({ "QUEST_LOG_UPDATE", "QUEST_REMOVED", "BAG_UPDATE_DELAYED" }) do
            if SM.FireTestEvent then SM.FireTestEvent(e) end
        end
        flush()
    end
    for _, d in ipairs(SM.GetAllQuestlines()) do
        if d.title == os.getenv("STORY") then
            SM.InvalidateProgressCache()
            local a, b, c, e = SM.GetCampaignProgress(d)
            io.stdout:write("finished now: " .. tostring(SM.IsStoryFinished(d)) .. "  progress: " .. tostring(a) .. "/" .. tostring(b) .. " chapters, " .. tostring(c) .. "/" .. tostring(e) .. " quests\n")
            for _, ch in ipairs(SM.GetAllChapters(d)) do local x, y = SM.GetChapterQuestCount(ch); io.stdout:write("  chapter " .. ch.chapter .. ": " .. x .. "/" .. y .. " quests\n") end
        end
    end
    os.exit(0)
end
if mode == "leveltext" then
    for _, d in ipairs(SM.GetAllQuestlines()) do
        if d.class then io.stdout:write(d.title .. ": " .. tostring(SM.GetRecommendedLevelText and SM.GetRecommendedLevelText(d)) .. "\n") end
    end
    os.exit(0)
end
if mode == "progresscheck" then
    -- Checks every story this character has, as _Dev/tools/
    -- story-progress-check.mjs runs it for each race and class. Each problem
    -- is a line "PROBLEM <kind> | <story> | <detail>":
    --   empty-chapter       a chapter shown with no quest for the character
    --                       (it drew as 0 / 0 quests)
    --   finished-untouched  a story finished with no quest done
    --   lookup              a quest the character can do that a turn-in
    --                       doesn't find (no banner, no story in chat)
    --   legacy              a Legacy challenge only on chapters the character
    --                       doesn't see (WoW Forever, the only client that
    --                       shows them)
    --   side-quests         a chapter with main quests that its optional
    --                       quests alone complete
    local function problem(kind, story, detail)
        io.stdout:write(("PROBLEM %s | %s | %s\n"):format(kind, story, detail))
    end
    local done = {}
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function(id) return done[id] or false end)
    rawset(C_QuestLog, "GetLogIndexForQuestID", function() return nil end)
    GetQuestLogIndexByID = function() return 0 end
    local function useDone(set)
        done = set
        SM.InvalidateProgressCache()
    end
    local function forPlayer(q) return SM.IsQuestForPlayer(q) and not SM.ShouldHideQuest(q) end
    local function challengesOf(ch)
        return ch.legacyChallenges or (ch.legacyChallenge and { ch.legacyChallenge }) or {}
    end
    local stories = SM.GetAllQuestlines()

    useDone({})
    for _, data in ipairs(stories) do
        local chapters = SM.GetAllChapters(data)
        local shown, onShown, hasMainQuest = {}, {}, false
        for _, ch in ipairs(chapters) do
            shown[ch] = true
            for _, pair in ipairs(challengesOf(ch)) do onShown[pair[1]] = true end
            local quests = ch.quests or {}
            local any = false
            for _, q in ipairs(quests) do
                if SM.IsQuestForPlayer(q) then any = true end
                if forPlayer(q) then
                    if not q.optional and q.id then hasMainQuest = true end
                    for _, id in ipairs(SM.GetQuestIDs(q)) do
                        local story = SM.FindQuestStory(id)
                        if not story then
                            problem("lookup", data.title, ("%s (%d) in %s isn't found on turn-in"):format(q.name or "?", id, ch.chapter))
                        end
                    end
                end
            end
            if #quests > 0 and not any then problem("empty-chapter", data.title, ch.chapter) end
        end
        if hasMainQuest and SM.IsStoryFinished(data) then
            problem("finished-untouched", data.title, "finished with no quest done")
        end
        for _, section in ipairs(SM.ForeverWindow and { data.prereqs or {}, data.chapters or {}, data.insurrection or {} } or {}) do
            for _, ch in ipairs(section) do
                if not shown[ch] and SM.IsContentAvailableForClient(ch)
                    and not (ch.faction and ch.faction ~= UnitFactionGroup("player")) then
                    for _, pair in ipairs(challengesOf(ch)) do
                        if not onShown[pair[1]] then
                            problem("legacy", data.title, ("challenge %d is only on %s, which this character doesn't see"):format(pair[1], ch.chapter))
                        end
                    end
                end
            end
        end
    end

    -- Every optional quest done and no main one. A quest that is a main quest
    -- anywhere stays undone, so a shared ID can't stand in for it.
    local optional, main = {}, {}
    for _, data in ipairs(stories) do
        for _, ch in ipairs(SM.GetAllChapters(data)) do
            for _, q in ipairs(ch.quests or {}) do
                for _, id in ipairs(SM.GetQuestIDs(q)) do
                    if q.optional then optional[id] = true else main[id] = true end
                end
            end
        end
    end
    for id in pairs(main) do optional[id] = nil end
    useDone(optional)
    for _, data in ipairs(stories) do
        for _, ch in ipairs(SM.GetAllChapters(data)) do
            local mainQuests = 0
            for _, q in ipairs(ch.quests or {}) do
                if forPlayer(q) and not q.optional then mainQuests = mainQuests + 1 end
            end
            local d, n = SM.GetChapterProgress(ch)
            if mainQuests > 0 and n > 0 and d >= n then problem("side-quests", data.title, ch.chapter) end
        end
    end
    os.exit(0)
end
if mode == "chapterinfo" then
    local function out(t) io.stdout:write(t .. "\n") end
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == os.getenv("STORY") then data = d end end
    assert(data, "no story")
    out(("%s: %d chapters"):format(data.title, #data.chapters))
    if os.getenv("ALL") then
        for _, c in ipairs(data.chapters) do
            local n = 0
            for _, q in ipairs(c.quests) do if SM.IsQuestForPlayer(q) then n = n + 1 end end
            out(("  %s [%s] lv%s: %d quests for player"):format(c.chapter, tostring(c.faction or "both"), tostring(c.requiredLevel), n))
        end
    end
    local ch = data.chapters[#data.chapters]
    out(("last chapter: %s (level %s), icon %s"):format(ch.chapter, tostring(ch.requiredLevel), tostring(data.chapterIcons and data.chapterIcons[ch.chapter])))
    for _, q in ipairs(ch.quests) do
        if SM.IsQuestForPlayer(q) then
            local loc = q.mapID and SM.GetClientLocation({ mapID = q.mapID, x = q.x, y = q.y })
            out(("  %d %s | %s | display %s | %s | map %s"):format(q.id, SM.L[q.name], SM.L[q.npc or ""] or "-", tostring(data.npcDisplayIDs[q.npc] or "MISSING"), SM.L[q.location or ""] or "-", loc and loc.mapID or "?"))
        end
    end
    out("summary: " .. SM.GetChapterText(ch, "summary"))
    os.exit(0)
end
if mode == "grouping" then
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
    local played, spoken = 0, 0
    PlaySoundFile = function() played = played + 1; return true, played end
    StopSound = function() end
    rawset(C_VoiceChat, "SpeakText", function() spoken = spoken + 1 end)
    local function out(s) io.stdout:write(s .. "\n") end
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
    local LABELS = { "Quest cards", "Narration", "Voices", "Volume", "Turn other sounds down", "Stop on leaving", "Text to speech", "Voice", "Minimap button" }
    local function startPage()
        SM.UpdateStoryDetail(nil); flush()
        SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
    end
    local function rowOf(label)
        for _, o in ipairs(ALL_OBJECTS) do
            if o.__text == label and o.__kind == "FontString" then
                local p = o.__parent
                if p and rawget(p, "def") then return p, o end
            end
        end
    end
    local function describe()
        local parts = {}
        for _, label in ipairs(LABELS) do
            local row = rowOf(label)
            if row then
                local level = row.def.indent or 0
                parts[#parts + 1] = string.rep("  ", level) .. (level > 0 and "└ " or "") .. label .. (row.__shown and "" or " (hidden)")
            end
        end
        return table.concat(parts, " | ")
    end
    local function speakers()
        SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
        local entry = SM.DetailUI.sJournalEntries[1]
        local shown = entry and entry.voice and entry.voice.__shown or false
        played, spoken = 0, 0
        if shown then entry.voice.__scripts.OnClick(entry.voice, "LeftButton"); flush() end
        return ("speakers %s, %d recordings, %d text-to-speech lines"):format(shown and "shown" or "hidden", played, spoken)
    end
    startPage()
    out("start page:            " .. describe())
    out("journal:               " .. speakers())
    startPage()
    local access = rowOf("Text to speech")
    access.__scripts.OnClick(access); flush()
    out("accessibility off:     " .. describe())
    out("journal:               " .. speakers())
    startPage(); access.__scripts.OnClick(access); flush()
    local narration = rowOf("Narration")
    narration.__scripts.OnClick(narration); flush()
    out("narration off:         " .. describe())
    out("journal:               " .. speakers())
    os.exit(0)
end

if mode == "settings" then
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function() return true end)
    rawset(C_TTSSettings, "GetSpeechVolume", function() return 100 end)
    local played, ttsVolumes, dialogDuring = 0, {}, {}
    PlaySoundFile = function() played = played + 1; dialogDuring[#dialogDuring + 1] = CVARS.Sound_DialogVolume; return true, played end
    StopSound = function() end
    rawset(C_VoiceChat, "SpeakText", function(_, _, _, volume) ttsVolumes[#ttsVolumes + 1] = volume end)
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
    SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
    local button = SM.DetailUI.sJournalEntries[1].voice
    local function out(s) io.stdout:write(s .. "\n") end

    -- Volume 50%: recordings lower the Dialog channel, then it comes back
    SM.SetJournalVolume(0.5)
    button.__scripts.OnClick(button, "LeftButton"); flush()
    out(("volume 50%%: %d clips, dialog volume while playing %s, after %s, tts volumes %s"):format(played, tostring(dialogDuring[1]), CVARS.Sound_DialogVolume, table.concat(ttsVolumes, ",")))

    -- a leftover from a session that ended mid-reading is put back at login
    CVARS.Sound_DialogVolume = "0.4"; StoryModeDB.loweredDialogVolume = { original = 0.8, applied = 0.4 }
    fire("PLAYER_LOGIN")
    out("leftover at login: dialog volume " .. CVARS.Sound_DialogVolume .. ", note kept: " .. tostring(StoryModeDB.loweredDialogVolume ~= nil))
    -- a player who moved it meanwhile keeps their value
    CVARS.Sound_DialogVolume = "0.9"; StoryModeDB.loweredDialogVolume = { original = 0.8, applied = 0.4 }
    fire("PLAYER_LOGIN")
    out("moved by the player: dialog volume " .. CVARS.Sound_DialogVolume)
    CVARS.Sound_DialogVolume = "0.8"

    -- logout mid-reading puts it back
    played = 0
    button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
    local lowered = CVARS.Sound_DialogVolume
    fire("PLAYER_LOGOUT")
    out("logout mid-reading: lowered " .. lowered .. ", after logout " .. CVARS.Sound_DialogVolume)
    button.__scripts.OnClick(button, "LeftButton"); flush()   -- stop it
    SM.SetJournalVolume(1)

    -- Stop on leaving: on stops when the journal goes away, off carries on
    for _, on in ipairs({ true, false }) do
        SM.SetJournalStopOnLeaving(on)
        played = 0
        button.__scripts.OnClick(button, "LeftButton"); flushOnce(); flushOnce()
        local before = played
        button.__shown = false; button.__scripts.OnHide(button)
        flush()
        out(("stop on leaving %s: %d clip(s) before leaving, %d in all"):format(on and "on" or "off", before, played))
        if not on then button.__shown = true; button.__scripts.OnClick(button, "LeftButton"); flush() end
    end
    SM.SetJournalStopOnLeaving(true)

    -- the right-click menu
    local menu = {}
    local function node(prefix)
        return setmetatable({}, { __index = function(_, k) return function(_, text) menu[#menu + 1] = prefix .. k .. ":" .. tostring(text); return node(prefix .. "  ") end end })
    end
    rawset(MenuUtil, "CreateContextMenu", function(owner, build) build(owner, node("")) end)
    button.__scripts.OnClick(button, "RightButton")
    out("menu: " .. table.concat(menu, " | "))

    -- the Forever start page rows
    if SM.ForeverWindow and SM.ForeverWindow.LayoutStartPage then
        SM.UpdateStoryDetail(nil); flush()
        SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
        local rows = {}
        for _, o in ipairs(ALL_OBJECTS) do
            if o.__text == "Volume" or o.__text == "Stop on leaving" or o.__text == "Voices" or o.__text == "100%" then
                local p = o.__parent
                while p and p.__parent and p.__parent ~= SM.DetailUI.detailChild and not rawget(p, "def") do p = p.__parent end
                rows[#rows + 1] = o.__text .. "=" .. ((p and p.__shown) and "shown" or "hidden")
            end
        end
        out("start page: " .. table.concat(rows, ", "))
    end
    os.exit(0)
end
if mode == "journal" then
    local done = os.getenv("COMPLETED")
    rawset(C_QuestLog, "IsQuestFlaggedCompleted", function(id)
        if not done then return true end
        for d in done:gmatch("%d+") do if tonumber(d) == id then return true end end
        return false
    end)
    local played, spoken = {}, 0
    PlaySoundFile = function(file, channel) played[#played + 1] = file .. " (" .. tostring(channel) .. ")"; return true, #played end
    StopSound = function() end
    rawset(C_VoiceChat, "SpeakText", function() spoken = spoken + 1 end)
    local data
    for _, d in ipairs(SM.GetAllQuestlines()) do if d.title == (os.getenv("STORY") or "The Shady Rest Inn") then data = d end end
    assert(data, "no Shady Rest Inn for this character")
    local layoutJournal = SM.LayoutJournalTab
    SM.LayoutJournalTab = function(...) return layoutJournal(...) end
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    if SM.PrimeCompletionCaches then SM.PrimeCompletionCaches() end
    SM.UpdateStoryDetail(data); flush(); SM.SetActiveTab("journal"); SM.LayoutDetailTab(); flush()
    io.stderr:write("current story: " .. tostring(SM.GetCurrentStoryData() and SM.GetCurrentStoryData().title) .. "\n")
    local entries = SM.DetailUI.sJournalEntries
    if SM.InvalidateProgressCache then SM.InvalidateProgressCache() end
    local dbg = {}
    for i, ch in ipairs(SM.GetAllChapters(data)) do local d, n = SM.GetChapterProgress(ch); dbg[#dbg + 1] = ch.chapter .. "=" .. d .. "/" .. n end
    io.stderr:write("entries " .. #entries .. ", read aloud " .. tostring(SM.CanReadJournalAloud()) .. ", " .. table.concat(dbg, " ") .. "\n")
    local button = entries[1] and entries[1].voice
    assert(button and button.__scripts.OnClick, "no speaker button on the first journal entry")
    if os.getenv("RECORDED_OFF") then SM.SetJournalRecordedVoices(false) end
    -- the right-click menu, with a root that lists what it was given
    local menu = {}
    local root
    root = setmetatable({}, { __index = function(_, k) return function(_, text) menu[#menu + 1] = k .. ":" .. tostring(text); return root end end })
    rawset(MenuUtil, "CreateContextMenu", function(owner, build) build(owner, root) end)
    button.__scripts.OnClick(button, "RightButton")
    local tipStart = #trace
    button.__scripts.OnEnter(button)
    local tip = {}
    for i = tipStart + 1, #trace do local s = trace[i]:match(':SetText%("(Voice: [^"]*)"') if s then tip[#tip + 1] = s end end
    button.__scripts.OnClick(button, "LeftButton"); flush()
    -- the Forever start page's settings: is the Recorded voices row shown?
    local row = "no start page"
    if SM.ForeverWindow and SM.ForeverWindow.LayoutStartPage then
        SM.ForeverWindow.LayoutStartPage(SM.DetailUI.detailChild, 40); flush()
        row = "no row"
        for _, o in ipairs(ALL_OBJECTS) do
            if o.__text == "Voices" then
                local p = o.__parent
                while p and p.__parent and p.__parent ~= SM.DetailUI.detailChild and not rawget(p, "def") do p = p.__parent end
                row = "row " .. ((p and p.__shown) and "shown" or "hidden")
            end
        end
    end
    tip[#tip + 1] = "| start page: " .. row
    io.stdout:write(("%s %s %s%s: %d recordings played, %d lines by text-to-speech | switch shown %s | menu: %s | tooltip: %s\n"):format(client, tostring(raceFile), tostring(sexArg),
        os.getenv("RECORDED_OFF") and " (switch off)" or "", #played, spoken, tostring(SM.HasVoicePacks()), table.concat(menu, ", "):sub(1, 70), table.concat(tip, " ")))
    for i = 1, math.min(3, #played) do io.stdout:write("   " .. played[i] .. "\n") end
    os.exit(0)
end
if mode and mode:match("^combat") then
    local stories = SM.GetAllQuestlines()
    local ui = SM.DetailUI
    local frame = SM.GetStoryModeFrame()
    local results = {}
    for _, tab in ipairs({ "story", "progress", "journal" }) do
        for index, data in ipairs(stories) do
            if index > 12 then break end
            COMBAT = false
            frame:Show(); if frame.__scripts.OnShow then frame.__scripts.OnShow(frame) end
            flush()
            SM.SetActiveTab(tab); SM.UpdateStoryDetail(data); flush(); SM.LayoutDetailTab()
            -- combat starts: "pre" = lockdown begins after PLAYER_REGEN_DISABLED, "post" = already on
            COMBAT = (mode == "combat-post")
            fire("PLAYER_REGEN_DISABLED")
            COMBAT = true
            local q = data.startQuest and data.startQuest.id or 1
            fire("QUEST_ACCEPTED", 1, q); fire("QUEST_LOG_UPDATE"); fire("QUEST_TURNED_IN", q)
            flush()
            COMBAT = false
            fire("PLAYER_REGEN_ENABLED"); flush()
        end
    end
    local keys = {}
    for k, n in rawpairs(BLOCKED) do keys[#keys + 1] = ("%5d  %s"):format(n, k) end
    table.sort(keys)
    io.stdout:write(("%s %s: %d different blocked calls\n"):format(client, mode, #keys))
    for i = 1, math.min(#keys, 12) do io.stdout:write("   " .. keys[i] .. "\n") end
    os.exit(0)
end
local stories = SM.GetAllQuestlines()
rec("== stories " .. #stories)
local ui = SM.DetailUI
local driven = 0
for index, data in ipairs(stories) do
    local chapters = SM.GetAllChapters(data)
    if #chapters >= 2 then
        driven = driven + 1
        rec(("== story %d %s (%d chapters)"):format(index, tostring(data.title), #chapters))
        StoryModeDB.selectedChapter = nil
        SM.SetActiveTab("progress")
        SM.UpdateStoryDetail(data)
        flush()
        SM.LayoutDetailTab()
        flush()
        rec("-- right arrow x2")
        click(ui.dTrackRightBtn); click(ui.dTrackRightBtn)
        rec("-- wheel up")
        click(ui.dTrackContainer, "OnMouseWheel", 1)
        rec("-- left arrow")
        click(ui.dTrackLeftBtn)
        rec("-- node 1, node last")
        click(ui.dTrackNodes[1]); click(ui.dTrackNodes[#chapters])
        for n = 1, #chapters do
            rec("-- node " .. n)
            click(ui.dTrackNodes[n])
            if ui.dMarkViewedBtn:IsShown() then rec("-- mark viewed"); click(ui.dMarkViewedBtn) end
        end
        rec("-- node hover")
        click(ui.dTrackNodes[1], "OnEnter"); click(ui.dTrackNodes[1], "OnLeave")
        if ui.dMarkViewedBtn:IsShown() then rec("-- mark viewed"); click(ui.dMarkViewedBtn) end
        if ui.dChapterAchievementCard:IsShown() then rec("-- achievement card hover"); click(ui.dChapterAchievementCard, "OnEnter"); click(ui.dChapterAchievementCard, "OnLeave") end
        rec("-- story tab and back")
        SM.SelectDetailTab("story", true); flush()
        SM.SelectDetailTab("progress", true); flush()
        rec("-- open to selection")
        SM.OpenStoryModeToSelection(data.id or data.title, 2, "progress"); flush()
    end
end
rec("== no story")
SM.UpdateStoryDetail(nil); flush()

local f = assert(io.open(traceOut, "w"))
f:write(table.concat(trace, "\n"), "\n")
f:close()
io.stdout:write(("%s: %d trace lines, %d stories driven\n"):format(client, #trace, driven))
