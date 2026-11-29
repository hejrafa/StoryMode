local _, SM = ...

-- Recorded journal narration. A voice pack holds recordings of the journal's
-- lines, each for a voice: a race and sex, as UnitRace's race file and
-- UnitSex name them ("Scourge_male", "Human_female"). Voice packs are addons
-- of their own that list StoryMode under Dependencies, such as
-- StoryMode_Voices_enUS (the English recordings), and register with:
--
--   StoryMode_RegisterVoicePack({
--       folder = "Interface\\AddOns\\<that addon>\\Voices\\",
--       voices = {
--           Scourge_male = {
--               { file = "ShadyRestInn\\Scourge_male_01.mp3", length = 12.4,
--                 text = "<the line, as the journal shows it in English>" },
--           },
--       },
--   })
--
-- The journal plays a line's recording when the character's voice has one
-- for that exact text, and reads the rest with text-to-speech. A line that
-- was reworded after it was recorded no longer matches, so it is read out
-- instead of playing the old wording, and other languages, whose lines
-- read differently, keep text-to-speech. length is the recording's length
-- in seconds: the game doesn't say when a sound file ends. Without a voice
-- pack the journal reads everything with text-to-speech, and the Recorded
-- voices setting doesn't show. _Dev/tools/voice-pack.mjs makes the
-- recordings and their entries.

local clipsByVoice = {}

-- A line as the journal compares it: spaces and line breaks run together.
local function LineKey(text)
    return (text:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", ""))
end

function StoryMode_RegisterVoicePack(pack)
    if type(pack) ~= "table" or type(pack.voices) ~= "table" then return end
    local folder = type(pack.folder) == "string" and pack.folder or ""
    for voice, lines in pairs(pack.voices) do
        if type(voice) == "string" and type(lines) == "table" then
            local clips = clipsByVoice[voice] or {}
            clipsByVoice[voice] = clips
            for _, line in ipairs(lines) do
                local length = type(line) == "table" and tonumber(line.length)
                if length and length > 0 and type(line.text) == "string" and type(line.file) == "string" then
                    clips[LineKey(line.text)] = { file = folder .. line.file, length = length }
                end
            end
        end
    end
end

-- The character's voice: "Scourge_male", or nil before the game knows.
function SM.GetCharacterVoiceKey()
    local _, raceFile = UnitRace("player")
    local sex = UnitSex("player")
    if type(raceFile) ~= "string" or (sex ~= 2 and sex ~= 3) then return nil end
    return raceFile .. (sex == 3 and "_female" or "_male")
end

-- Whether an installed voice pack holds recordings in the character's voice.
-- The Recorded voices setting only shows then.
function SM.HasVoiceClipsForCharacter()
    local voice = SM.GetCharacterVoiceKey()
    return voice ~= nil and next(clipsByVoice[voice] or {}) ~= nil
end

-- Recorded voices: on unless the player turned it off.
function SM.GetJournalRecordedVoices()
    return not (StoryModeDB and StoryModeDB.journalRecordedVoicesOff)
end

function SM.SetJournalRecordedVoices(on)
    StoryModeDB = StoryModeDB or {}
    StoryModeDB.journalRecordedVoicesOff = not on or nil
end

-- The recording of a journal line in the character's voice: { file, length },
-- or nil, as it is with Recorded voices off.
function SM.GetVoiceClip(text)
    if type(text) ~= "string" or not SM.GetJournalRecordedVoices() then return nil end
    local voice = SM.GetCharacterVoiceKey()
    local clips = voice and clipsByVoice[voice]
    return clips and clips[LineKey(text)] or nil
end
