local _, SM = ...
local L = SM.L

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

-- Narrator: whose voice reads the recordings. Unset is the character's own,
-- and so is a voice no installed pack has any more.
function SM.GetJournalNarrator()
    local voice = StoryModeDB and StoryModeDB.journalNarrator
    if type(voice) == "string" and next(clipsByVoice[voice] or {}) then return voice end
    return nil
end

function SM.SetJournalNarrator(voice)
    StoryModeDB = StoryModeDB or {}
    StoryModeDB.journalNarrator = voice or nil
end

local function NarratorVoiceKey()
    return SM.GetJournalNarrator() or SM.GetCharacterVoiceKey()
end

-- The voices installed packs have recordings in, sorted.
function SM.GetVoicePackVoices()
    local voices = {}
    for voice, clips in pairs(clipsByVoice) do
        if next(clips) then voices[#voices + 1] = voice end
    end
    table.sort(voices)
    return voices
end

-- Whether a voice pack is installed (one with any recordings). The
-- Recorded voices setting only shows then.
function SM.HasVoicePacks()
    for _, clips in pairs(clipsByVoice) do
        if next(clips) then return true end
    end
    return false
end

-- A voice's name in the game's own words, "Undead (Male)", and its race
-- alone. The race comes from the game's race list, by its race file.
local raceNames
local function RaceName(raceFile)
    if not raceNames then
        raceNames = {}
        if C_CreatureInfo and C_CreatureInfo.GetRaceInfo then
            for id = 1, 100 do
                local info = C_CreatureInfo.GetRaceInfo(id)
                if info and info.clientFileString and info.raceName and not raceNames[info.clientFileString] then
                    raceNames[info.clientFileString] = info.raceName
                end
            end
        end
    end
    return raceNames[raceFile] or raceFile
end

function SM.GetVoiceName(voice)
    local raceFile, sex = voice:match("^(.-)_(%a+)$")
    local race = RaceName(raceFile or voice)
    local sexName = sex == "female" and (type(FEMALE) == "string" and FEMALE or "Female")
        or (type(MALE) == "string" and MALE or "Male")
    return ("%s (%s)"):format(race, sexName), race
end

-- The narrator's name, for the speaker's tooltip.
function SM.GetNarratorName()
    local voice = NarratorVoiceKey()
    return voice and SM.GetVoiceName(voice) or nil
end

-- Recorded voices as one choice: Off, Your character, or a voice an
-- installed pack has. short is what the setting's box shows.
function SM.GetRecordedVoiceChoices()
    local choices = {
        { value = "off", text = L["Journal Recorded Off"] },
        { value = "character", text = L["Journal Narrator Character"] },
    }
    for _, voice in ipairs(SM.GetVoicePackVoices()) do
        local name, race = SM.GetVoiceName(voice)
        choices[#choices + 1] = { value = voice, text = name, short = race }
    end
    for _, choice in ipairs(choices) do choice.short = choice.short or choice.text end
    return choices
end

function SM.GetRecordedVoiceChoice()
    if not SM.GetJournalRecordedVoices() then return "off" end
    return SM.GetJournalNarrator() or "character"
end

function SM.SetRecordedVoiceChoice(value)
    SM.SetJournalRecordedVoices(value ~= "off")
    if value ~= "off" then SM.SetJournalNarrator(value ~= "character" and value or nil) end
end

-- Recorded voices: on unless the player turned it off.
function SM.GetJournalRecordedVoices()
    return not (StoryModeDB and StoryModeDB.journalRecordedVoicesOff)
end

function SM.SetJournalRecordedVoices(on)
    StoryModeDB = StoryModeDB or {}
    StoryModeDB.journalRecordedVoicesOff = not on or nil
end

-- The recording of a journal line in the narrator's voice: { file, length },
-- or nil, as it is with Recorded voices off.
function SM.GetVoiceClip(text)
    if type(text) ~= "string" or not SM.GetJournalRecordedVoices() then return nil end
    local voice = NarratorVoiceKey()
    local clips = voice and clipsByVoice[voice]
    return clips and clips[LineKey(text)] or nil
end
