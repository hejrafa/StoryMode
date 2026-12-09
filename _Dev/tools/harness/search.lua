-- The harness's search test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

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
