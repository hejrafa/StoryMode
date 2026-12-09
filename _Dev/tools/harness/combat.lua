-- The harness's combat-pre and combat-post tests (mode says which):
-- story-harness.lua runs them once it has loaded the addon, with the
-- harness's helpers (flush, fire, rec, trace, SM...) as globals.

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
