-- The harness's chapterinfo test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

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
-- The chapters this character is shown, with each quest's lock: professions
-- count here, unlike in the list above.
for _, c in ipairs(SM.GetAllChapters(data)) do
    out("  shown: " .. c.chapter)
    for i, q in ipairs(c.quests) do
        if SM.IsQuestForPlayer(q) and not SM.LacksQuestProfession(q) then
            out(("    %s %s%s"):format(tostring(q.id), q.name, cardLock(data, c, i) and " (locked)" or ""))
        end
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
