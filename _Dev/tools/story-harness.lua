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
-- out>, so two runs can be compared (harness/trace.lua). A mode runs one
-- probe, harness/<mode>.lua, and exits:
--   progresscheck   the story checks story-progress-check.mjs runs for every
--                   race and class: PROBLEM lines (see the mode)
--   prereqcheck     the prerequisite checks story-prerequisite-check.mjs runs
--                   for every race and class (see the mode)
--   locks           a story's cards as a character with these quests done and
--                   in the log sees them, with the story's next quest: STORY,
--                   DONE, INLOG, CHAPTERS (their names), TRACK=a quest ID for
--                   what Track Quest says, TEXTS=1 for each chapter's intro and
--                   journal entry
--   finishcheck     replays a turn-in: STORY, DONE, INLOG, TURNIN, LAG=1
--   chapterinfo     a story's chapters for the character: STORY, ALL=1
--   leveltext       the class stories' level ranges as the cards show them
--   challenges      Legacy challenge cards per chapter: STORIES, EARNED and
--                   LEGACY_LUA, a file of the Legacy achievements' names and
--                   categories (LEGACY_NAMES, LEGACY_CATS, LEGACY_CAT_OF)
-- and the probes written for earlier UI work (mappin, search, narrator,
-- absvol, pageturn, dialogoff, sentences, midclick, fade, others, letterdone,
-- letter, sections, scrollreset, grouping, settings, journal, combat-pre and
-- combat-post), each reading what its file says.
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

-- ── helpers the tests share ─────────────────────────────────────────────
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

-- ── the test ────────────────────────────────────────────────────────────
-- Each test is a file in harness/ beside this one, named for its mode
-- (combat-pre and combat-post share combat.lua); with no mode, or one with
-- no file, trace.lua. A test runs with these as globals besides the game's,
-- and what it sets as a global is the game's, as the addon sees it.
local TEST_GLOBALS = {
    root = root, client = client, faction = faction, raceFile = raceFile, sexArg = sexArg,
    mode = mode, traceOut = traceOut, SM = SM, methods = methods, trace = trace, rec = rec,
    flush = flush, flushOnce = flushOnce, fire = fire, rawpairs = rawpairs,
    cardLock = cardLock, plainText = plainText,
}
local testEnv = setmetatable({}, { __index = setmetatable(TEST_GLOBALS, { __index = _G }), __newindex = _G })
local testDir = (arg and arg[0] or ""):match("^(.*)[/\\]") or "."
local function testPath(name) return testDir .. "/harness/" .. name .. ".lua" end
local function exists(path)
    local file = io.open(path)
    if file then file:close() end
    return file ~= nil
end
local test = mode and (mode:match("^combat") and "combat" or mode)
if not (test and exists(testPath(test))) then test = "trace" end
assert(loadfile(testPath(test), "t", testEnv))()
