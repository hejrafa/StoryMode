-- The harness's challenges test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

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
