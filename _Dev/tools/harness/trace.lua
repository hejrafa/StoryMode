-- story-harness.lua with no mode: drives the Progress tab of every story
-- with two chapters or more and writes every recorded call to the trace
-- file, so two runs can be compared.

local function click(o, script, ...)
    local fn = o and o.__scripts and o.__scripts[script or "OnClick"]
    if fn then fn(o, ...) end
    flush()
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
