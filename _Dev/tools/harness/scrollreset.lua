-- The harness's scrollreset test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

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
