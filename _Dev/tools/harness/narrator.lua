-- The harness's narrator test: story-harness.lua runs it once it has
-- loaded the addon, with the harness's helpers (flush, fire, rec, trace,
-- SM...) as globals.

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
