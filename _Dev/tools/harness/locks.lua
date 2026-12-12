-- The harness's locks test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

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
        if os.getenv("TEXTS") then
            for _, field in ipairs({ "summary", "recap" }) do
                io.stdout:write(("    %s: %s\n"):format(field, tostring(SM.GetChapterText(ch, field)):sub(1, 90)))
            end
        end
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
