-- The harness's leveltext test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

for _, d in ipairs(SM.GetAllQuestlines()) do
    if d.class then io.stdout:write(d.title .. ": " .. tostring(SM.GetRecommendedLevelText and SM.GetRecommendedLevelText(d)) .. "\n") end
end
os.exit(0)
