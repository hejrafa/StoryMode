local _, SM = ...
local L = SM.L

-- A chapter's journal entry. An optional quest keeps its own lines (recap),
-- which join the entry only once the player has done it, after the paragraph
-- its recapAfter names (or at the end), so the journal never tells an optional
-- quest that wasn't played.
local function GetJournalRecap(ch)
    local recap = SM.GetChapterText(ch, "recap")
    if not recap then return nil end
    local extras
    for _, q in ipairs(ch.quests or {}) do
        if q.recap and SM.IsQuestForPlayer(q) and not SM.ShouldHideQuest(q) and SM.IsQuestEntryComplete(q) then
            extras = extras or {}
            extras[#extras + 1] = q
        end
    end
    if not extras then return recap end

    local paragraphs = {}
    for paragraph in (recap .. "\n\n"):gmatch("(.-)\n\n") do
        paragraphs[#paragraphs + 1] = paragraph
    end
    local out = {}
    for p = 0, #paragraphs do
        if p > 0 then out[#out + 1] = paragraphs[p] end
        for _, q in ipairs(extras) do
            if math.min(q.recapAfter or #paragraphs, #paragraphs) == p then
                out[#out + 1] = SM.ApplyGenderTokens(q.recap)
            end
        end
    end
    return table.concat(out, "\n\n")
end

-- A chapter's entry joins the journal once the chapter is done. A chapter of
-- optional errands only is rarely done in full, so when its quests carry
-- lines of their own, its entry joins once one of those is done and grows
-- with the others. A chapter whose entry tells all of its quests itself (no
-- lines of their own) still waits for all of them.
local function IsChapterInJournal(ch)
    local done, total = SM.GetChapterProgress(ch)
    if total > 0 and done == total then return true end
    local anyDone = false
    for _, q in ipairs(ch.quests or {}) do
        if SM.IsQuestForPlayer(q) and not SM.ShouldHideQuest(q) then
            if not q.optional then return false end
            if q.recap and SM.IsQuestEntryComplete(q) then anyDone = true end
        end
    end
    return anyDone
end

-- ── Read aloud ──────────────────────────────────────────────────────
-- The journal read in the character's own voice through the game's
-- text-to-speech: a system voice of the character's sex that speaks the
-- client's language, or the one picked from the speaker's right-click menu.
-- The speaker beside a chapter title reads from that chapter to the end of
-- the journal, a paragraph at a time; clicking it again stops. With a voice
-- pack (Code/Core/VoicePacks.lua) and its Narration on, a line with a
-- recording in the narrator's voice plays that instead.

local Voice = CreateFrame("Frame")
Voice.serial = 0

local PARAGRAPH_PAUSE = 0.35
local CHAPTER_PAUSE = 0.9
local DIALOG_WATCH = 0.2    -- seconds between looks at the Dialog channel
local RESUME_PAUSE = 0.6    -- before a held recording plays again
local IDLE_ALPHA = 0.55
-- The chat frame's voice button art (chatframe-button-icon-voicechat), a
-- speaker and its sound lines, without its drop shadow: Art/Icons/
-- journal_speaker, where the art fills 29 of the 32 pixels. Idle, only the
-- speaker shows (the art's left part); reading adds the lines.
local SPEAKER_TEXTURE = "Interface\\AddOns\\StoryMode\\Art\\Icons\\journal_speaker"
local SPEAKER_ART = 29 / 32
local SPEAKER_PART = 14 / 29
local SPEAKER_SIZE = 22

-- Voices whose name tells their sex: the usual Windows and macOS voices of
-- the client languages. lang is a hint for names only one language uses; a
-- full name that says its language wins. Other voices (the novelty ones
-- too) are never picked automatically, only by hand.
local KNOWN_VOICES = {}
local function KnownVoices(sex, lang, names)
    for name in names:gmatch("[^,]+") do
        KNOWN_VOICES[name] = { sex = sex, lang = lang }
    end
end
KnownVoices(2, "en", "david,mark,george,james,richard,sean,ravi,alex,tom,evan,nathan,oliver,aaron,arthur,gordon,lee,rishi")
KnownVoices(3, "en", "zira,hazel,susan,catherine,linda,heera,samantha,victoria,karen,moira,tessa,fiona,veena,ava,allison,zoe,serena,kate,joelle,noelle,matilda,nicky,isha")
KnownVoices(2, "de", "stefan,markus,yannick,viktor,martin")
KnownVoices(3, "de", "hedda,katja,anna,petra,steffi")
KnownVoices(2, "fr", "paul,thomas,nicolas,claude,jacques")
KnownVoices(3, "fr", "hortense,julie,caroline,amélie,audrey,aurélie,chantal,marie")
KnownVoices(2, "es", "pablo,raul,jorge,juan,diego,carlos")
KnownVoices(3, "es", "laura,sabina,mónica,paulina,marisol,angélica,isabela,soledad")
KnownVoices(2, "it", "cosimo,luca")
KnownVoices(3, "it", "elsa,lucia,alice,federica,paola")
KnownVoices(2, "pt", "felipe")
KnownVoices(3, "pt", "maria,luciana,fernanda,joana,catarina")
KnownVoices(2, "ru", "pavel,yuri")
KnownVoices(3, "ru", "irina,milena,katya")
KnownVoices(3, "ko", "heami,yuna,sora")
KnownVoices(2, "zh", "kangkang,zhiwei,li-mu")
KnownVoices(3, "zh", "huihui,yaoyao,hanhan,yating,tingting,ting-ting,mei-jia,sin-ji,yu-shu,lili,shan-shan,ya-ling")
KnownVoices(2, nil, "daniel")  -- English on macOS, Portuguese on Windows
KnownVoices(3, nil, "helena")  -- German on macOS, Spanish on Windows

local LANGUAGE_WORDS = {
    en = { "english" }, de = { "german", "deutsch" }, fr = { "french", "français" },
    es = { "spanish", "español" }, it = { "italian", "italiano" }, pt = { "portuguese", "português" },
    ru = { "russian", "русский" }, ko = { "korean", "한국어" }, zh = { "chinese", "中文", "taiwan" },
}

local function VoiceKey(name)
    name = name:gsub("^Microsoft%s+", "")
    return (name:match("^[^%s%(]+") or name):lower()
end

local function VoiceLanguage(name)
    local code = name:match("%f[%a](%l%l)[_%-]%u%u%f[%A]")
    if code then return code end
    local lower = name:lower()
    for lang, words in pairs(LANGUAGE_WORDS) do
        for _, word in ipairs(words) do
            if lower:find(word, 1, true) then return lang end
        end
    end
    local known = KNOWN_VOICES[VoiceKey(name)]
    return known and known.lang
end

local function ClientLanguage()
    return ((GetLocale and GetLocale()) or "enUS"):sub(1, 2)
end

local function CharacterSex()
    return UnitSex and UnitSex("player") == 3 and 3 or 2
end

local function SavedVoiceKey(sex)
    return sex == 3 and "female" or "male"
end

local function SavedVoiceName(sex)
    local saved = StoryModeDB and StoryModeDB.journalVoice
    return saved and saved[SavedVoiceKey(sex)]
end

local function SetSavedVoiceName(sex, name)
    if not StoryModeDB then return end
    StoryModeDB.journalVoice = StoryModeDB.journalVoice or {}
    StoryModeDB.journalVoice[SavedVoiceKey(sex)] = name
end

local function GetVoices()
    return (C_VoiceChat.GetTtsVoices and C_VoiceChat.GetTtsVoices()) or {}
end

local function SettingsVoiceID(kind)
    local types = Enum and Enum.TtsVoiceType
    local id = types and types[kind]
    if id == nil then id = kind == "Standard" and 0 or 1 end
    return C_TTSSettings.GetVoiceOptionID and C_TTSSettings.GetVoiceOptionID(id)
end

-- The journal is read two ways, each with a section of its own in the
-- settings and the speaker's menu, with the same options: Narration, the
-- recordings of an installed voice pack (only there with one), and Text to
-- speech, the computer's voice. Each has its own switch, Voice, Volume,
-- Turn other sounds down and Stop on leaving. A reading with any recording
-- in it follows Narration's Turn other sounds down and Stop on leaving;
-- the lines text to speech reads in it keep its own voice and volume.
local NARRATION, SPEECH = "narration", "speech"
SM.JOURNAL_NARRATION, SM.JOURNAL_SPEECH = NARRATION, SPEECH

-- Each section's saved settings, kept as StoryModeDB.<key>. Text to speech
-- keeps the keys the journal's single set of settings had.
local SECTION_KEYS = {
    [NARRATION] = { off = "journalNarrationOff", volume = "journalNarrationVolume",
        keepOthers = "journalNarrationKeepOtherSounds", keepReading = "journalNarrationKeepReading" },
    [SPEECH] = { off = "journalTextToSpeechOff", volume = "journalVolume",
        keepOthers = "journalKeepOtherSounds", keepReading = "journalKeepReading" },
}

local function Saved(section, field)
    local keys = SECTION_KEYS[section] or SECTION_KEYS[SPEECH]
    return StoryModeDB and StoryModeDB[keys[field]]
end

local function SetSaved(section, field, value)
    local keys = SECTION_KEYS[section] or SECTION_KEYS[SPEECH]
    StoryModeDB = StoryModeDB or {}
    StoryModeDB[keys[field]] = value
end

-- Volume: how loud the section reads, 10% to 100%, whatever the game's own
-- volumes are set to (only its Master volume still applies).
local VOLUME_STEPS = { 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1 }

function SM.GetJournalVolume(section)
    local volume = tonumber(Saved(section, "volume"))
    for _, step in ipairs(VOLUME_STEPS) do
        if volume == step then return step end
    end
    return 1
end

function SM.GetJournalVolumeChoices()
    local choices = {}
    for i, step in ipairs(VOLUME_STEPS) do
        choices[i] = { value = step, text = ("%d%%"):format(math.floor(step * 100 + 0.5)) }
    end
    return choices
end

-- Narration: the voice pack's recordings, on unless the player turned them
-- off. Off, a recording playing stops, and the journal reads with text to
-- speech alone.
function SM.GetJournalNarration()
    return not Saved(NARRATION, "off")
end

function SM.SetJournalNarration(on)
    SetSaved(NARRATION, "off", not on or nil)
    if not on and Voice.sound then Voice:Stop() end
end

-- Text to speech: the computer's voice, for everyone, and with Narration on
-- for the lines that have no recording. On unless the player turned it off;
-- off, a line it was reading stops.
function SM.GetJournalTextToSpeech()
    return not Saved(SPEECH, "off")
end

function SM.SetJournalTextToSpeech(on)
    SetSaved(SPEECH, "off", not on or nil)
    if not on and Voice.speaking then Voice:Stop() end
end

-- Stop on leaving: the reading stops when the player leaves the journal
-- (another tab or story, or closing the window), unless turned off.
function SM.GetJournalStopOnLeaving(section)
    return not Saved(section, "keepReading")
end

function SM.SetJournalStopOnLeaving(section, on)
    SetSaved(section, "keepReading", not on or nil)
end

-- Whether the reading going on now stops on leaving, by its section's
-- setting.
local function StopsOnLeaving()
    return SM.GetJournalStopOnLeaving(Voice.section or SPEECH)
end

local function SpeechRateAndVolume()
    local rate = C_TTSSettings.GetSpeechRate and C_TTSSettings.GetSpeechRate() or 0
    return rate, math.floor(100 * SM.GetJournalVolume(SPEECH) + 0.5)
end

-- Volumes the reading sets, each a game setting the client saves: the
-- Dialog channel to Narration's Volume while recordings play (they play
-- there, and a sound file has no volume of its own), up or down from the
-- player's own level, and with Turn other sounds down the music, ambience
-- and sound effects turned down to Spoken's levels for the whole reading
-- (the reading's section's Turn other sounds down).
-- Those fade, down as the reading starts and back up when it ends; a
-- reading that starts while they fade back up turns them round. Each value
-- is written down before it is changed and put back when the reading ends,
-- at logout (a /reload too, at once), or at the next login if the game
-- closed mid-reading. A volume the player moved meanwhile, mid-fade too,
-- is theirs and stays.
local DIALOG_VOLUME = "Sound_DialogVolume"
local OTHER_SOUNDS = { Sound_MusicVolume = 0.3, Sound_AmbienceVolume = 0.4, Sound_SFXVolume = 0.6 }
local FADE_DOWN, FADE_UP = 0.6, 1.2   -- seconds
local FADE_STEP = 0.03                -- seconds between a fade's volume changes
local lowered = {}   -- [volume] = { original, applied (as last set), restoring }
local fades = {}     -- [volume] = { from, to, elapsed, duration }
local fader = CreateFrame("Frame")

local function Volume(cvar)
    return tonumber(GetCVar(cvar)) or 1
end

local function SaveLowered()
    StoryModeDB = StoryModeDB or {}
    local copy
    for cvar, values in pairs(lowered) do
        copy = copy or {}
        copy[cvar] = { original = values.original, applied = values.applied }
    end
    StoryModeDB.loweredVolumes = copy
end

local function Write(cvar, value)
    SetCVar(cvar, value)
    lowered[cvar].applied = Volume(cvar)
end

-- Whether the player moved a volume since the reading last set it.
local function Moved(cvar)
    return math.abs(Volume(cvar) - lowered[cvar].applied) >= 0.005
end

-- Leaves a volume as it is now, the player's again.
local function Release(cvar)
    lowered[cvar], fades[cvar] = nil, nil
end

local sinceStep = 0
local function StepFades(_, elapsed)
    sinceStep = sinceStep + elapsed
    if sinceStep < FADE_STEP then return end
    for cvar, fade in pairs(fades) do
        if Moved(cvar) then
            Release(cvar)
        else
            fade.elapsed = fade.elapsed + sinceStep
            local t = math.min(1, fade.elapsed / fade.duration)
            Write(cvar, fade.from + (fade.to - fade.from) * t * t * (3 - 2 * t))
            if t >= 1 then
                fades[cvar] = nil
                if lowered[cvar].restoring then Release(cvar) end
            end
        end
    end
    sinceStep = 0
    SaveLowered()
    if not next(fades) then fader:SetScript("OnUpdate", nil) end
end

-- Takes a volume to value, at once or over duration seconds.
local function SetVolume(cvar, value, duration)
    if duration then
        fades[cvar] = { from = Volume(cvar), to = value, elapsed = 0, duration = duration }
        fader:SetScript("OnUpdate", StepFades)
    else
        fades[cvar] = nil
        Write(cvar, value)
    end
end

-- Sets a volume for the reading, once: to target, or target(the player's
-- level), at once or fading over duration seconds.
local function HoldVolume(cvar, target, duration)
    local values = lowered[cvar]
    if values and Moved(cvar) then
        Release(cvar)
        values = nil
    end
    if values and not values.restoring then return end
    local original = values and values.original or Volume(cvar)
    local value = type(target) == "function" and target(original) or target
    if values then
        values.restoring = nil
    elseif math.abs(original - value) < 0.005 then
        return
    else
        lowered[cvar] = { original = original, applied = original }
    end
    SetVolume(cvar, value, duration)
    SaveLowered()
end

-- Puts a volume back to the player's level, at once or fading over
-- duration seconds.
local function RestoreVolume(cvar, duration)
    local values = lowered[cvar]
    if not values then return end
    if Moved(cvar) then
        Release(cvar)
    elseif duration then
        values.restoring = true
        SetVolume(cvar, values.original, duration)
    else
        SetCVar(cvar, values.original)
        Release(cvar)
    end
    SaveLowered()
end

-- fade: the other sounds fade back up (the Dialog channel goes back at
-- once: the recordings are over).
local function RestoreVolumes(fade)
    for cvar in pairs(lowered) do
        RestoreVolume(cvar, fade and cvar ~= DIALOG_VOLUME and FADE_UP or nil)
    end
end

local function SetDialogVolume()
    HoldVolume(DIALOG_VOLUME, SM.GetJournalVolume(NARRATION))
end

-- Turn other sounds down: on unless the player turned it off.
function SM.GetJournalLowerOthers(section)
    return not Saved(section, "keepOthers")
end

local function LowerOtherSounds()
    if not SM.GetJournalLowerOthers(Voice.section or SPEECH) then return end
    for cvar, share in pairs(OTHER_SOUNDS) do
        HoldVolume(cvar, function(original) return original * share end, FADE_DOWN)
    end
end

function SM.SetJournalLowerOthers(section, on)
    SetSaved(section, "keepOthers", not on or nil)
    -- A reading of that section now follows at once.
    if not Voice.segments or (Voice.section or SPEECH) ~= section then return end
    if on then
        LowerOtherSounds()
    else
        for cvar in pairs(OTHER_SOUNDS) do RestoreVolume(cvar, FADE_UP) end
    end
end

local volumeEvents = CreateFrame("Frame")
volumeEvents:RegisterEvent("PLAYER_LOGIN")
volumeEvents:RegisterEvent("PLAYER_LOGOUT")
volumeEvents:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGOUT" then return RestoreVolumes() end
    -- Volumes a session lowered and never put back: it ended mid-reading.
    -- (loweredDialogVolume: where the first builds with Volume kept the
    -- Dialog one.)
    local leftovers = StoryModeDB and StoryModeDB.loweredVolumes or {}
    local dialog = StoryModeDB and StoryModeDB.loweredDialogVolume
    if type(dialog) == "table" then leftovers[DIALOG_VOLUME] = leftovers[DIALOG_VOLUME] or dialog end
    for cvar, values in pairs(leftovers) do
        if type(values) == "table" and tonumber(values.original) and tonumber(values.applied)
            and math.abs(Volume(cvar) - values.applied) < 0.005 then
            SetCVar(cvar, values.original)
        end
    end
    if StoryModeDB then StoryModeDB.loweredVolumes, StoryModeDB.loweredDialogVolume = nil, nil end
end)

function SM.SetJournalVolume(section, volume)
    SetSaved(section, "volume", volume ~= 1 and volume or nil)
    -- A recording playing now takes Narration's new volume (text to speech
    -- takes its own from the next line).
    if section == NARRATION and (lowered[DIALOG_VOLUME] or Voice.sound) then
        RestoreVolume(DIALOG_VOLUME)
        if Voice.sound then SetDialogVolume() end
    end
end

-- The voice for the character: the one picked by hand, else the best known
-- voice of the character's sex in the client's language (the game's own
-- text-to-speech choices and premium voices first), else the game's
-- standard voice.
local function PickVoice()
    local voices = GetVoices()
    local sex = CharacterSex()
    local saved = SavedVoiceName(sex)
    local standard, alternate = SettingsVoiceID("Standard"), SettingsVoiceID("Alternate")
    local language = ClientLanguage()
    local best, bestScore
    for _, voice in ipairs(voices) do
        local name = voice.name or ""
        if saved and name == saved then return voice.voiceID, name end
        local known = KNOWN_VOICES[VoiceKey(name)]
        local lang = VoiceLanguage(name)
        if known and known.sex == sex and (lang == nil or lang == language) then
            local score = lang == language and 4 or 1
            if voice.voiceID == standard then score = score + 2 elseif voice.voiceID == alternate then score = score + 1 end
            local lower = name:lower()
            if lower:find("premium", 1, true) or lower:find("enhanced", 1, true) or lower:find("natural", 1, true) then
                score = score + 3
            end
            if not bestScore or score > bestScore then best, bestScore = voice, score end
        end
    end
    if best then return best.voiceID, best.name end
    for _, voice in ipairs(voices) do
        if voice.voiceID == standard then return voice.voiceID, voice.name end
    end
    local first = voices[1]
    return first and first.voiceID or 0, first and first.name
end

local function SpeechText(text)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    text = text:gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|H.-|h(.-)|h", "%1")
    text = text:gsub("|n", " "):gsub("[<>]", ""):gsub("%s+", " ")
    return strtrim(text)
end

-- Whether the client has text to speech at all.
function SM.CanReadJournalAloud()
    return C_VoiceChat and C_VoiceChat.SpeakText and C_VoiceChat.GetTtsVoices and C_TTSSettings and true or false
end

-- Whether the Dialog channel, which recordings play on, can be heard at
-- all: the game's sound and the channel are both switched on.
local function DialogChannelOn()
    return tonumber(GetCVar("Sound_EnableAllSound")) ~= 0 and tonumber(GetCVar("Sound_EnableDialog")) ~= 0
end

-- Whether Text to speech reads: everything, or with Narration the lines
-- without a recording.
local function CanSpeakText()
    return SM.CanReadJournalAloud() and SM.GetJournalTextToSpeech()
end

-- Whether Narration plays recordings: a voice pack is installed and
-- Narration is on.
local function CanPlayRecordings()
    return SM.HasVoicePacks() and SM.GetJournalNarration()
end

local function ShowSpeakerLines(button, shown)
    local part = shown and 1 or SPEAKER_PART
    button.icon:SetWidth(SPEAKER_SIZE * part)
    button.icon:SetTexCoord(0, SPEAKER_ART * part, 0, SPEAKER_ART)
end

-- Speakers outside the journal, such as the start page letter's
-- (SM.CreateReadAloudButton).
Voice.extraButtons = {}

local function UpdateButton(button)
    local reading = Voice.segments and button.chapter and button.chapter == Voice.chapter
    ShowSpeakerLines(button, reading)
    if reading then
        if not button.pulse:IsPlaying() then button.pulse:Play() end
    else
        button.pulse:Stop()
        button.icon:SetAlpha(button:IsMouseOver() and 1 or IDLE_ALPHA)
    end
end

function Voice.UpdateButtons()
    local entries = SM.DetailUI and SM.DetailUI.sJournalEntries
    for _, entry in ipairs(entries or {}) do
        if entry.voice then UpdateButton(entry.voice) end
    end
    for _, button in ipairs(Voice.extraButtons) do UpdateButton(button) end
end

-- Resets without touching the speech: never stop speech from inside the
-- FINISHED event (that crashes the game).
function Voice:Finish()
    self.serial = self.serial + 1
    self.segments, self.pos, self.data, self.chapter = nil, nil, nil, nil
    self.speaking, self.utterance, self.utterance2 = nil, nil, nil
    self.sound, self.dialogWasOn, self.section = nil, nil, nil
    RestoreVolumes(true)
    self:UnregisterAllEvents()
    Voice.UpdateButtons()
end

function Voice:Stop()
    local speaking, sound = self.speaking, self.sound
    self:Finish()
    if speaking and C_VoiceChat.StopSpeakingText then C_VoiceChat.StopSpeakingText() end
    if sound and StopSound then StopSound(sound) end
end

-- On to the next line once this one is over.
function Voice:Advance()
    self.speaking, self.utterance, self.utterance2 = nil, nil, nil
    self.sound = nil
    self.pos = self.pos + 1
    local nextSegment = self.segments[self.pos]
    if not nextSegment then return self:Finish() end
    self:SpeakNext(nextSegment.pause)
end

function Voice:SpeakSegment()
    local segment = self.segments and self.segments[self.pos]
    if not segment then return self:Finish() end
    self.chapter = segment.chapter
    if Voice.onSegment then Voice.onSegment(segment) end
    self.serial = self.serial + 1
    local serial = self.serial
    if segment.clip then
        -- The Dialog channel went off after the reading started: hold the
        -- recordings rather than reading the line out instead.
        if self.dialogWasOn and not DialogChannelOn() then return self:WaitForDialog() end
        if self:PlayClip(segment.clip, serial) then return end
    end
    self.speaking, self.utterance, self.utterance2 = true, nil, nil
    self:RegisterEvent("VOICE_CHAT_TTS_PLAYBACK_STARTED")
    self:RegisterEvent("VOICE_CHAT_TTS_PLAYBACK_FINISHED")
    pcall(self.RegisterEvent, self, "VOICE_CHAT_TTS_PLAYBACK_FAILED")
    Voice.UpdateButtons()
    local rate, volume = SpeechRateAndVolume()
    if not pcall(C_VoiceChat.SpeakText, PickVoice(), segment.text, rate, volume, false) then
        return self:Finish()
    end
    -- Speech another addon stops ends without a FINISHED event: give up once
    -- the line has had far longer than it needs.
    C_Timer.After(10 + #segment.text / 4, function()
        if self.serial == serial then self:Finish() end
    end)
end

-- Plays a line's recording on the dialog channel. The game doesn't say when a
-- sound file ends, so the next line follows the recording's length. False
-- when the file won't play (the line is then read out).
function Voice:PlayClip(clip, serial)
    SetDialogVolume()
    local willPlay, sound = PlaySoundFile(clip.file, "Dialog")
    if not willPlay then return false end
    self.sound = sound
    Voice.UpdateButtons()
    self:WatchDialog(serial)
    C_Timer.After(clip.length, function()
        if self.serial == serial then self:Advance() end
    end)
    return true
end

-- Another addon can switch the Dialog channel off mid-reading: Spoken does
-- while its quest voices speak, so the NPC's own voice doesn't talk over
-- them, and a recording playing then goes silent. The reading holds, and
-- once the channel is back it plays that paragraph again from its start.
-- (Off before the reading started, the channel is the player's choice, and
-- the lines are read out instead, as for a missing recording.)
function Voice:WatchDialog(serial)
    C_Timer.After(DIALOG_WATCH, function()
        if self.serial ~= serial or not self.sound then return end
        if DialogChannelOn() then return self:WatchDialog(serial) end
        local sound = self.sound
        self.sound = nil
        if StopSound then StopSound(sound) end
        self.serial = self.serial + 1   -- the recording's own end no longer counts
        self:WaitForDialog()
    end)
end

function Voice:WaitForDialog()
    local serial = self.serial
    C_Timer.After(DIALOG_WATCH, function()
        if self.serial ~= serial then return end
        if not DialogChannelOn() then return self:WaitForDialog() end
        self:SpeakNext(RESUME_PAUSE)
    end)
end

function Voice:SpeakNext(delay)
    local serial = self.serial
    C_Timer.After(math.max(delay or 0, 0.05), function()
        if self.serial == serial then self:SpeakSegment() end
    end)
end

local function SplitParagraphs(text)
    local paragraphs = {}
    for paragraph in (text .. "\n\n"):gmatch("(.-)\n\n") do
        if paragraph:find("%S") then paragraphs[#paragraphs + 1] = paragraph end
    end
    return paragraphs
end

-- Whether a journal entry ({ title, recap }) has a recording Narration
-- plays, in the narrator's voice, for its title or any of its lines.
local function EntryHasRecording(item)
    if not item or not CanPlayRecordings() then return false end
    if SM.GetVoiceClip(SpeechText(item.title or "")) then return true end
    for _, paragraph in ipairs(SplitParagraphs(item.recap or "")) do
        for line in paragraph:gmatch("[^\n]+") do
            if SM.GetVoiceClip(SpeechText(line)) then return true end
        end
    end
    return false
end

-- Whether an entry gets a speaker: Text to speech is on, or Narration has
-- a recording of one of its lines.
local function EntryCanBeRead(item)
    return CanSpeakText() or EntryHasRecording(item)
end

-- shown: the journal's entries in order ({ chapter, title, recap }). Each
-- line knows its entry and paragraph (0 for the title), so the journal's
-- pages can follow the reading.
function Voice:Play(data, shown, index)
    local segments = {}
    for i = index, #shown do
        local item = shown[i]
        local title = SpeechText(item.title or "")
        if title ~= "" then
            segments[#segments + 1] = { chapter = item.chapter, entry = i, paragraph = 0, text = title, pause = CHAPTER_PAUSE }
        end
        for p, paragraph in ipairs(SplitParagraphs(item.recap)) do
            for line in paragraph:gmatch("[^\n]+") do
                local text = SpeechText(line)
                if text ~= "" then
                    segments[#segments + 1] = { chapter = item.chapter, entry = i, paragraph = p, text = text, pause = PARAGRAPH_PAUSE }
                end
            end
        end
    end
    if #segments == 0 then return end
    -- With Narration on, lines recorded in the narrator's voice play their
    -- recording. Once any line has one, a chapter title without one is left
    -- out rather than read in a second voice. With Text to speech off, only
    -- recordings play.
    local recordings, recorded = CanPlayRecordings(), false
    for _, segment in ipairs(segments) do
        segment.clip = recordings and SM.GetVoiceClip(segment.text) or nil
        recorded = recorded or segment.clip ~= nil
    end
    local speak = CanSpeakText()
    if recorded or not speak then
        local kept = {}
        for _, segment in ipairs(segments) do
            if segment.clip or (speak and segment.paragraph > 0) then kept[#kept + 1] = segment end
        end
        segments = kept
    end
    if #segments == 0 then return end
    local wasSpeaking = self.speaking or self.sound
    self:Stop()
    self.segments, self.pos, self.data = segments, 1, data
    -- A reading with recordings is Narration's, for its Turn other sounds
    -- down and Stop on leaving.
    self.section = recorded and NARRATION or SPEECH
    self.dialogWasOn = DialogChannelOn()
    LowerOtherSounds()
    self.chapter = segments[1].chapter
    Voice.UpdateButtons()
    self:SpeakNext(wasSpeaking and 0.15 or 0)
end

Voice:SetScript("OnEvent", function(self, event, arg1, arg2)
    if not self.speaking then return end
    if event == "VOICE_CHAT_TTS_PLAYBACK_STARTED" then
        -- One payload (the utterance) on current clients; older ones send
        -- numConsumers first.
        if self.utterance == nil then self.utterance, self.utterance2 = arg1, arg2 end
    elseif event == "VOICE_CHAT_TTS_PLAYBACK_FAILED" then
        self:Finish()
    elseif event == "VOICE_CHAT_TTS_PLAYBACK_FINISHED" then
        if self.utterance == nil then return end
        if arg1 ~= self.utterance and (arg2 == nil or arg2 ~= self.utterance2) then return end
        self:Advance()
    end
end)

-- Whether the chapter beside this speaker plays a recording.
local function ChapterHasRecording(button)
    return EntryHasRecording(button.journal and button.index and button.journal[button.index])
end

-- Styled like the minimap button's: a title, then plain lines.
local function ShowVoiceTooltip(button)
    local tooltip = SM.Tooltip
    if not tooltip then return end
    tooltip:SetOwner(button, "ANCHOR_RIGHT")
    tooltip:ClearLines()
    tooltip:AddLine(L["Journal Voice Tooltip Title"])
    local _, name = PickVoice()
    if ChapterHasRecording(button) then name = SM.GetNarratorName() or L["Journal Voice Recorded"] end
    if name then tooltip:AddLine(L["Journal Voice Current"]:format(name)) end
    local reading = Voice.segments and Voice.chapter == button.chapter
    tooltip:AddLine(reading and L["Journal Stop Reading"] or L["Journal Read Aloud"])
    if MenuUtil and MenuUtil.CreateContextMenu then
        tooltip:AddLine(L["Journal Voice Hint"])
    end
    tooltip._minW = 0
    tooltip:Show()
end

local function ChooseVoice(sex, name)
    SetSavedVoiceName(sex, name)
    -- A sample in the new voice, unless the journal is being read (the next
    -- paragraph takes the new voice then).
    if Voice.segments or not TEXT_TO_SPEECH_SAMPLE_TEXT then return end
    local voiceID = PickVoice()
    local rate, volume = SpeechRateAndVolume()
    if C_VoiceChat.StopSpeakingText then C_VoiceChat.StopSpeakingText() end
    C_Timer.After(0.1, function()
        if not Voice.segments then pcall(C_VoiceChat.SpeakText, voiceID, TEXT_TO_SPEECH_SAMPLE_TEXT, rate, volume, false) end
    end)
end

-- The voices that speak the client's language (or don't say), to pick one
-- for this character's sex: { value, text } with Automatic (value false)
-- first. The start page's Journal voice row (ForeverWindow.lua) steps
-- through them.
function SM.GetJournalVoiceChoices()
    local sex, language = CharacterSex(), ClientLanguage()
    local saved = SavedVoiceName(sex)
    local choices = { { value = false, text = L["Journal Voice Automatic"] } }
    for _, voice in ipairs(GetVoices()) do
        local name = voice.name
        local lang = name and VoiceLanguage(name)
        if name and (lang == nil or lang == language or name == saved) then
            choices[#choices + 1] = { value = name, text = name }
        end
    end
    return choices
end

-- The voice picked by hand for this character's sex, or false (Automatic).
function SM.GetJournalVoice()
    return SavedVoiceName(CharacterSex()) or false
end

function SM.SetJournalVoice(name)
    ChooseVoice(CharacterSex(), name or nil)
end

-- A section's Voice as the settings take it: its choices ({ value, text }),
-- the one chosen, and a setter. Narration's are the voice pack's voices
-- (Code/Core/VoicePacks.lua), Text to speech's the computer's.
function SM.GetJournalVoiceSetting(section)
    if section == NARRATION then
        return SM.GetRecordedVoiceChoices, SM.GetRecordedVoiceChoice, SM.SetRecordedVoiceChoice
    end
    return SM.GetJournalVoiceChoices, SM.GetJournalVoice, SM.SetJournalVoice
end

-- A section's options in the speaker's menu, in the Forever start page's
-- order: Voice, Volume, Turn other sounds down, Stop on leaving.
local function AddSectionOptions(menu, section)
    local choices, get, set = SM.GetJournalVoiceSetting(section)
    local voice = menu:CreateButton(L["Setting Journal Voice"])
    for _, choice in ipairs(choices()) do
        voice:CreateRadio(choice.text,
            function() return get() == choice.value end,
            function() set(choice.value) end)
    end
    if voice.SetScrollMode then voice:SetScrollMode(360) end
    local volume = menu:CreateButton(L["Journal Volume"])
    for _, choice in ipairs(SM.GetJournalVolumeChoices()) do
        volume:CreateRadio(choice.text,
            function() return SM.GetJournalVolume(section) == choice.value end,
            function() SM.SetJournalVolume(section, choice.value) end)
    end
    menu:CreateCheckbox(L["Journal Lower Others"],
        function() return SM.GetJournalLowerOthers(section) end,
        function() SM.SetJournalLowerOthers(section, not SM.GetJournalLowerOthers(section)) end)
    menu:CreateCheckbox(L["Journal Stop On Leaving"],
        function() return SM.GetJournalStopOnLeaving(section) end,
        function() SM.SetJournalStopOnLeaving(section, not SM.GetJournalStopOnLeaving(section)) end)
end

local function ShowVoiceMenu(owner)
    if not (MenuUtil and MenuUtil.CreateContextMenu) then return end
    if SM.Tooltip then SM.Tooltip:Hide() end
    MenuUtil.CreateContextMenu(owner, function(_, root)
        -- The start page's sections. Without a voice pack, Text to speech's
        -- options alone (turning it off here would take the speaker away).
        -- With one, Narration and then Text to speech: a click turns each on
        -- or off, and its options open beside it.
        local speech = SM.CanReadJournalAloud()
        if not SM.HasVoicePacks() then
            if speech then AddSectionOptions(root, SPEECH) end
            return
        end
        local narration = root:CreateCheckbox(L["Journal Narration"],
            function() return SM.GetJournalNarration() end,
            function() SM.SetJournalNarration(not SM.GetJournalNarration()) end)
        AddSectionOptions(narration, NARRATION)
        if not speech then return end
        local textToSpeech = root:CreateCheckbox(L["Journal Accessibility Voice"],
            function() return SM.GetJournalTextToSpeech() end,
            function() SM.SetJournalTextToSpeech(not SM.GetJournalTextToSpeech()) end)
        AddSectionOptions(textToSpeech, SPEECH)
    end)
end

local function GetVoiceButton(entry, parent)
    if entry.voice then return entry.voice end
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(SPEAKER_SIZE, SPEAKER_SIZE)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(SPEAKER_TEXTURE)
    icon:SetPoint("LEFT")
    icon:SetHeight(SPEAKER_SIZE)
    icon:SetAlpha(IDLE_ALPHA)
    button.icon = icon
    ShowSpeakerLines(button, false)
    local pulse = icon:CreateAnimationGroup()
    pulse:SetLooping("BOUNCE")
    local fade = pulse:CreateAnimation("Alpha")
    fade:SetFromAlpha(1)
    fade:SetToAlpha(0.5)
    fade:SetDuration(0.7)
    button.pulse = pulse

    button:SetScript("OnClick", function(self, mouseButton)
        if mouseButton == "RightButton" then return ShowVoiceMenu(self) end
        if Voice.segments and Voice.chapter == self.chapter then
            Voice:Stop()
        else
            Voice:Play(self.data, self.journal, self.index)
        end
        ShowVoiceTooltip(self)
    end)
    button:SetScript("OnEnter", function(self)
        self.icon:SetAlpha(1)
        ShowVoiceTooltip(self)
    end)
    button:SetScript("OnLeave", function()
        if SM.Tooltip then SM.Tooltip:Hide() end
        Voice.UpdateButtons()
    end)
    -- Leaving the journal (another tab or story, or closing the window)
    -- stops the reading, unless Stop on leaving is off.
    button:SetScript("OnHide", function(self)
        if Voice.pageTurning or not StopsOnLeaving() then return end
        if self.keepReading and self.keepReading() then return end
        if Voice.segments and Voice.chapter == self.chapter then Voice:Stop() end
    end)
    entry.voice = button
    return button
end

-- A speaker for text outside the journal, such as the start page's letter.
-- Its owner sets what it reads as a journal speaker's: chapter (whatever
-- marks this reading), data, journal ({ { chapter, title, recap } }) and
-- index. home is the page it belongs to: with Stop on leaving on, the
-- reading stops when home hides, not when only the speaker does (turning
-- to another of home's pages).
function SM.CreateReadAloudButton(parent, home)
    local button = GetVoiceButton({}, parent)
    if home then
        button.keepReading = function() return home:IsVisible() end
        home:HookScript("OnHide", function()
            if Voice.pageTurning or not StopsOnLeaving() then return end
            if Voice.segments and Voice.chapter == button.chapter then Voice:Stop() end
        end)
    end
    Voice.extraButtons[#Voice.extraButtons + 1] = button
    return button
end

-- Whether text ({ title, recap }) gets a speaker, as a journal entry would.
function SM.CanReadJournalEntry(item)
    return EntryCanBeRead(item)
end

-- ── Pages (WoW Forever) ─────────────────────────────────────────────
-- On WoW Forever the journal is a spellbook page, and it turns its pages as
-- the spellbook does instead of scrolling, with the spellbook's paging
-- control at the bottom right (ForeverWindow.lua). Chapters flow from page to
-- page a paragraph at a time: a title never ends a page without its first
-- paragraph, and a chapter that runs on carries on at the top of the next
-- page. Read aloud, the journal turns to the page being read.

local PAGE = {
    top = 30,          -- the header's top, and the text's on later pages
    headerGap = 18,    -- from the subline to the first chapter title
    titleGap = 22,     -- from a title's top line to its text: divider and gaps
    entryGap = 20,     -- between a chapter's text and the next title
    bottom = 56,       -- kept clear above the page's bottom for the paging control
    fallbackH = 490,   -- the page's height before the window has been laid out
}

local pages = { list = {}, where = {}, current = 1 }
local pageHost = {}
local pageBodies = {}
local measureText

-- The height text takes in a body's font at width.
local function TextHeight(text, width, ref)
    if not measureText then
        measureText = SM.NoShadow(SM.GetDetailChild():CreateFontString(nil, "ARTWORK", "QuestFont"))
        measureText:SetJustifyH("LEFT")
        measureText:SetWordWrap(true)
        measureText:SetPoint("TOPLEFT", SM.GetDetailChild(), "TOPLEFT", 0, 0)
        measureText:SetAlpha(0)
    end
    local font, size, flags = ref:GetFont()
    if font then measureText:SetFont(font, size, flags) end
    measureText:SetSpacing(ref:GetSpacing() or 4)
    measureText:SetWidth(width)
    measureText:SetText(text)
    return measureText:GetStringHeight() or 0
end

local function GetPageBody(index, ref)
    local body = pageBodies[index]
    if not body then
        body = SM.NoShadow(SM.ForeverWindow.GetJournalLayer():CreateFontString(nil, "ARTWORK", "QuestFont"))
        body:SetJustifyH("LEFT")
        body:SetWordWrap(true)
        pageBodies[index] = body
    end
    local font, size, flags = ref:GetFont()
    if font then body:SetFont(font, size, flags) end
    body:SetSpacing(ref:GetSpacing() or 4)
    body:SetTextColor(ref:GetTextColor())
    return body
end

-- Splits the entries ({ titleH, paragraphs }) into pages of blocks, each
-- with its top: a chapter's title, or a run of its paragraphs. where[e][p]
-- is the page of entry e's paragraph p (0: its title).
local function BuildPages(entries, width, ref, firstTop, limit)
    local list, where = { {} }, {}
    local page, y = list[1], firstTop
    local function NewPage()
        page = {}
        list[#list + 1] = page
        y = PAGE.top
    end
    for e, entry in ipairs(entries) do
        where[e] = {}
        local paragraphs = entry.paragraphs
        local titleH = entry.titleH + PAGE.titleGap
        local firstH = paragraphs[1] and TextHeight(paragraphs[1], width, ref) or 0
        if #page > 0 and y + titleH + firstH > limit then NewPage() end
        page[#page + 1] = { entry = e, top = y }
        where[e][0] = #list
        y = y + titleH

        local run, runTop, runH = {}, y, 0
        local function EndRun()
            if #run == 0 then return end
            page[#page + 1] = { entry = e, top = runTop, text = table.concat(run, "\n\n") }
            y = runTop + runH
        end
        for p, paragraph in ipairs(paragraphs) do
            local text = #run > 0 and (table.concat(run, "\n\n") .. "\n\n" .. paragraph) or paragraph
            local h = TextHeight(text, width, ref)
            if #run > 0 and runTop + h > limit then
                EndRun()
                NewPage()
                run, runTop, runH = { paragraph }, y, TextHeight(paragraph, width, ref)
            else
                run[#run + 1] = paragraph
                runH = h
            end
            where[e][p] = #list
        end
        EndRun()
        y = y + PAGE.entryGap
    end
    return list, where
end

-- The text a chapter carries on to a later page lives on the journal page's
-- layer, which the start page shows too (ForeverWindow.lua): hidden there,
-- and the reading stops (it would turn the journal's pages). ShowPage shows
-- the text again.
function SM.HideJournalPageText()
    if StopsOnLeaving() then Voice:Stop() end
    for _, body in ipairs(pageBodies) do body:Hide() end
end

-- Shows page n of the journal laid out last.
local function ShowPage(n)
    local layout = pages.layout
    if not layout then return end
    n = math.max(1, math.min(n, #pages.list))
    pages.current = n
    local ui = SM.DetailUI
    local detailChild, CP, contentW = ui.detailChild, ui.CP, layout.contentW
    local foreverWindow = SM.ForeverWindow

    Voice.pageTurning = true
    for _, entry in ipairs(ui.sJournalEntries) do
        entry.title:Hide()
        entry.body:Hide()
        if entry.voice then entry.voice:Hide() end
    end
    for _, body in ipairs(pageBodies) do body:Hide() end
    foreverWindow.HideJournalDividers(1)
    Voice.pageTurning = false

    ui.sJournalHeader:SetShown(n == 1)
    ui.sJournalSubline:SetShown(n == 1)

    local bodyIndex = 0
    for _, block in ipairs(pages.list[n] or {}) do
        local item = layout.shown[block.entry]
        local entry = SM.GetJournalEntry(block.entry)
        if block.text then
            bodyIndex = bodyIndex + 1
            local body = GetPageBody(bodyIndex, entry.body)
            body:ClearAllPoints()
            body:SetPoint("TOPLEFT", detailChild, "TOPLEFT", CP, -block.top)
            body:SetWidth(contentW)
            body:SetText(block.text)
            body:Show()
        else
            entry.title:ClearAllPoints()
            entry.title:SetPoint("TOPLEFT", detailChild, "TOPLEFT", CP, -block.top)
            entry.title:SetPoint("TOPRIGHT", detailChild, "TOPRIGHT", -CP, -block.top)
            entry.title:SetText(item.title)
            entry.title:Show()
            foreverWindow.PlaceJournalDivider(block.entry, entry.title, contentW)
            local voice = EntryCanBeRead(item) and GetVoiceButton(entry, detailChild)
            if voice then
                voice.chapter, voice.data, voice.journal, voice.index = item.chapter, layout.data, layout.shown, block.entry
                voice:ClearAllPoints()
                voice:SetPoint("RIGHT", entry.title, "RIGHT", 0, 0)
                voice.icon:SetVertexColor(entry.title:GetTextColor())
                voice:Show()
            end
        end
    end
    Voice.UpdateButtons()

    local pager = pages.pager
    if pager then
        pager:SetMaxPages(#pages.list)
        pager.currentPage = n
        pager:UpdateControls()
    end
end

function pageHost:OnPageChanged()
    if pages.pager then ShowPage(pages.pager:GetCurrentPage()) end
end

-- The reading voice turns to the page it's reading.
Voice.onSegment = function(segment)
    local layer = SM.ForeverWindow and SM.ForeverWindow.GetJournalLayer and SM.ForeverWindow.GetJournalLayer()
    if not (pages.layout and pages.layout.data == Voice.data and layer and layer:IsVisible()) then return end
    -- A reading that carries on past leaving (Stop on leaving off) leaves
    -- the start page, which shares the journal's layer, alone.
    local foreverWindow = SM.ForeverWindow
    if foreverWindow.IsStartPageShown and foreverWindow.IsStartPageShown() then return end
    local where = pages.where[segment.entry]
    local page = where and where[segment.paragraph or 0]
    if page and page ~= pages.current then
        -- The spellbook's page turn, as the paging control plays it.
        if SOUNDKIT and SOUNDKIT.IG_ABILITY_PAGE_TURN then PlaySound(SOUNDKIT.IG_ABILITY_PAGE_TURN) end
        ShowPage(page)
    end
end

-- The mouse wheel turns the pages, and leaving the journal (another tab, no
-- story, or closing the window) stops the reading, wherever its chapter is.
local function HookPageFrames(detailScroll, layer)
    if pages.hooked then return end
    pages.hooked = true
    detailScroll:HookScript("OnMouseWheel", function(_, delta)
        local pager = pages.pager
        if not (pager and pages.layout and layer:IsVisible() and #pages.list > 1) then return end
        -- The start page shares the journal page and turns its own pages.
        local foreverWindow = SM.ForeverWindow
        if foreverWindow and foreverWindow.IsStartPageShown and foreverWindow.IsStartPageShown() then return end
        if delta > 0 then pager:PreviousPage() else pager:NextPage() end
    end)
    layer:HookScript("OnHide", function()
        if StopsOnLeaving() then Voice:Stop() end
    end)
end

local function LayoutJournalPages(data, contentW)
    local ui = SM.DetailUI
    local detailChild, detailScroll, CP = ui.detailChild, ui.detailScroll, ui.CP
    local sJournalHeader, sJournalSubline = ui.sJournalHeader, ui.sJournalSubline
    local sJournalEmptyTitle, sJournalEmptyText = ui.sJournalEmptyTitle, ui.sJournalEmptyText
    local foreverWindow = SM.ForeverWindow
    local layer = foreverWindow.GetJournalLayer()
    pages.pager = pages.pager or foreverWindow.GetJournalPager(detailScroll, pageHost)
    HookPageFrames(detailScroll, layer)

    if Voice.data and Voice.data ~= data and StopsOnLeaving() then Voice:Stop() end
    if contentW <= 20 then contentW = (detailChild:GetWidth() or 0) - CP * 2 end
    if contentW <= 20 then contentW = 500 end
    local viewH = detailScroll:GetHeight() or 0
    if viewH < 200 then viewH = PAGE.fallbackH end

    local quest = SM.FindNextQuest(data)
    local done = SM.GetCampaignProgress(data)
    SM.FactionUI:HideAll()
    ui.sFactionHeader:Hide()

    sJournalHeader:SetText(quest and L["Journal Header"] or L["Journal Header Complete"])
    sJournalHeader:ClearAllPoints()
    sJournalHeader:SetPoint("TOP", detailChild, "TOP", 0, -PAGE.top)
    sJournalSubline:ClearAllPoints()
    sJournalSubline:SetPoint("TOP", sJournalHeader, "BOTTOM", 0, -4)
    sJournalSubline:SetPoint("LEFT", detailChild, "LEFT", CP, 0)
    sJournalSubline:SetPoint("RIGHT", detailChild, "RIGHT", -CP, 0)
    sJournalSubline:SetWidth(contentW)

    -- The finished chapters' entries, as the scrolling journal has them.
    local shown, entries = {}, {}
    for _, ch in ipairs(SM.GetAllChapters(data)) do
        local recap = IsChapterInJournal(ch) and GetJournalRecap(ch)
        if recap then
            local index = #shown + 1
            shown[index] = { chapter = ch, title = ch.chapter, recap = recap }
            local entry = SM.GetJournalEntry(index)
            entry.title:SetJustifyH("LEFT")
            entry.title:SetText(ch.chapter)
            entries[index] = { titleH = entry.title:GetStringHeight() or 16, paragraphs = SplitParagraphs(recap) }
        end
    end

    if pages.layout and pages.layout.data ~= data then pages.current = 1 end
    pages.layout = { data = data, shown = shown, contentW = contentW }

    if #shown == 0 then
        -- Nothing to tell yet: one page with the empty message.
        pages.list, pages.where, pages.current = { {} }, {}, 1
        ShowPage(1)
        sJournalHeader:Hide()
        sJournalSubline:Hide()
        sJournalEmptyTitle:ClearAllPoints()
        sJournalEmptyTitle:SetPoint("TOP", detailChild, "TOP", 0, -math.max(150, math.floor(viewH * 0.42)))
        sJournalEmptyTitle:SetPoint("LEFT", detailChild, "LEFT", CP, 0)
        sJournalEmptyTitle:SetPoint("RIGHT", detailChild, "RIGHT", -CP, 0)
        if done > 0 then
            sJournalEmptyTitle:SetText(L["Journal No Recaps Title"])
            sJournalEmptyText:SetText(L["Journal No Recaps Text"])
        else
            sJournalEmptyTitle:SetText(L["Journal Empty Title"])
            sJournalEmptyText:SetText(L["Journal Empty Text"])
        end
        sJournalEmptyTitle:Show()
        sJournalEmptyText:ClearAllPoints()
        sJournalEmptyText:SetPoint("TOPLEFT", sJournalEmptyTitle, "BOTTOMLEFT", 0, -8)
        sJournalEmptyText:SetPoint("TOPRIGHT", sJournalEmptyTitle, "BOTTOMRIGHT", 0, -8)
        sJournalEmptyText:SetWidth(contentW)
        sJournalEmptyText:Show()
    else
        sJournalEmptyTitle:Hide()
        sJournalEmptyText:Hide()
        local headerH = (sJournalHeader:GetStringHeight() or 16) + 4 + (sJournalSubline:GetStringHeight() or 14)
        local ref = SM.GetJournalEntry(1).body
        pages.list, pages.where = BuildPages(entries, contentW, ref, PAGE.top + headerH + PAGE.headerGap, viewH - PAGE.bottom)
        ShowPage(pages.current)
    end

    -- A page never scrolls.
    detailChild:SetHeight(viewH)
    detailScroll:SetVerticalScroll(0)
end

function SM.LayoutJournalTab(data, w, contentW, visibleContentW)
    local ui = SM.DetailUI
    local detailChild = ui.detailChild
    local detailScroll = ui.detailScroll
    local CP = ui.CP
    local sJournalHeader = ui.sJournalHeader
    local sJournalSubline = ui.sJournalSubline
    local sJournalEmptyTitle = ui.sJournalEmptyTitle
    local sJournalEmptyText = ui.sJournalEmptyText
    local sFactionHeader = ui.sFactionHeader
    local sJournalEntries = ui.sJournalEntries
    local FactionUI = SM.FactionUI
    -- On WoW Forever the journal is a spellbook page (ForeverWindow.lua): its
    -- text is the spellbook's ink, and each chapter title sits on the left
    -- above the spellbook's divider.
    local foreverWindow = SM.ForeverWindow
    local ink = foreverWindow and foreverWindow.JournalInk
    if ink then
        for _, text in ipairs({ sJournalHeader, sJournalSubline, sJournalEmptyTitle, sJournalEmptyText }) do
            text:SetTextColor(ink[1], ink[2], ink[3])
        end
        for _, entry in ipairs(sJournalEntries) do
            entry.title:SetTextColor(ink[1], ink[2], ink[3])
            entry.body:SetTextColor(ink[1], ink[2], ink[3])
        end
        if foreverWindow.GetJournalLayer and foreverWindow.GetJournalLayer() then
            for i = 1, #SM.GetAllChapters(data) do
                local entry = SM.GetJournalEntry(i)
                entry.title:SetTextColor(ink[1], ink[2], ink[3])
                entry.body:SetTextColor(ink[1], ink[2], ink[3])
            end
            return LayoutJournalPages(data, contentW)
        end
    end
        -- ── JOURNAL TAB layout ──────────────────────────────────────────
        -- Show recap for each completed chapter (no spoilers for future ones)
        local chapters = SM.GetAllChapters(data)
        local journalIdx = 0
        local hasAnyRecap = false
        local quest = SM.FindNextQuest(data)
        local done = SM.GetCampaignProgress(data)
        local lastAnchor = sJournalHeader
        local shown = {}
        if Voice.data and Voice.data ~= data and StopsOnLeaving() then Voice:Stop() end

        -- Factions live in the contextual left panel on the Journal tab.
        FactionUI:HideAll()
        sFactionHeader:Hide()

        sJournalHeader:SetText(quest and L["Journal Header"] or L["Journal Header Complete"])
        sJournalHeader:ClearAllPoints()
        sJournalHeader:SetPoint("TOP", detailChild, "TOP", 0, -18)
        sJournalHeader:Show()

        sJournalSubline:ClearAllPoints()
        sJournalSubline:SetPoint("TOP", sJournalHeader, "BOTTOM", 0, -4)
        sJournalSubline:SetPoint("LEFT", detailChild, "LEFT", CP, 0)
        sJournalSubline:SetPoint("RIGHT", detailChild, "RIGHT", -CP, 0)
        if contentW > 20 then sJournalSubline:SetWidth(contentW) end
        sJournalSubline:Show()

        for ci, ch in ipairs(chapters) do
            local chComplete = IsChapterInJournal(ch)
            local recap = GetJournalRecap(ch)
            if chComplete and recap then
                journalIdx = journalIdx + 1
                hasAnyRecap = true
                local entry = SM.GetJournalEntry(journalIdx)

                -- Chapter title
                entry.title:ClearAllPoints()
                if journalIdx == 1 then
                    entry.title:SetPoint("TOP", sJournalSubline, "BOTTOM", 0, -18)
                else
                    local prev = sJournalEntries[journalIdx - 1]
                    entry.title:SetPoint("TOP", prev.body, "BOTTOM", 0, -20)
                end
                entry.title:SetPoint("LEFT", detailChild, "LEFT", CP, 0)
                entry.title:SetPoint("RIGHT", detailChild, "RIGHT", -CP, 0)
                entry.title:SetText(ch.chapter)
                entry.title:Show()
                if ink then
                    entry.title:SetJustifyH("LEFT")
                    entry.title:SetTextColor(ink[1], ink[2], ink[3])
                    entry.body:SetTextColor(ink[1], ink[2], ink[3])
                end
                local divider = ink and foreverWindow.PlaceJournalDivider(journalIdx, entry.title, contentW)

                -- Recap body
                entry.body:ClearAllPoints()
                if divider then
                    entry.body:SetPoint("TOP", divider, "BOTTOM", 0, -8)
                else
                    entry.body:SetPoint("TOP", entry.title, "BOTTOM", 0, -6)
                end
                entry.body:SetPoint("LEFT", detailChild, "LEFT", CP, 0)
                entry.body:SetPoint("RIGHT", detailChild, "RIGHT", -CP, 0)
                entry.body:SetText(recap)
                entry.body:Show()

                shown[journalIdx] = { chapter = ch, title = ch.chapter, recap = recap }
                local voice = EntryCanBeRead(shown[journalIdx]) and GetVoiceButton(entry, detailChild)
                if voice then
                    voice.chapter, voice.data, voice.journal, voice.index = ch, data, shown, journalIdx
                    voice:ClearAllPoints()
                    voice:SetPoint("RIGHT", entry.title, "RIGHT", 0, 0)
                    voice.icon:SetVertexColor(entry.title:GetTextColor())
                    voice:Show()
                elseif entry.voice then
                    entry.voice:Hide()
                end

                lastAnchor = entry.body
            end
        end
        if ink then foreverWindow.HideJournalDividers(journalIdx + 1) end

        if not hasAnyRecap then
            sJournalHeader:Hide()
            sJournalSubline:Hide()
            local emptyTop = -math.max(150, math.floor((detailScroll:GetHeight() or 420) * 0.42))
            sJournalEmptyTitle:ClearAllPoints()
            sJournalEmptyTitle:SetPoint("TOP", detailChild, "TOP", 0, emptyTop)
            sJournalEmptyTitle:SetPoint("LEFT", detailChild, "LEFT", CP, 0)
            sJournalEmptyTitle:SetPoint("RIGHT", detailChild, "RIGHT", -CP, 0)
            if done > 0 then
                sJournalEmptyTitle:SetText(L["Journal No Recaps Title"])
                sJournalEmptyText:SetText(L["Journal No Recaps Text"])
            else
                sJournalEmptyTitle:SetText(L["Journal Empty Title"])
                sJournalEmptyText:SetText(L["Journal Empty Text"])
            end
            sJournalEmptyTitle:Show()
            sJournalEmptyText:ClearAllPoints()
            sJournalEmptyText:SetPoint("TOPLEFT", sJournalEmptyTitle, "BOTTOMLEFT", 0, -8)
            sJournalEmptyText:SetPoint("TOPRIGHT", sJournalEmptyTitle, "BOTTOMRIGHT", 0, -8)
            if contentW > 20 then sJournalEmptyText:SetWidth(contentW) end
            sJournalEmptyText:Show()
            lastAnchor = sJournalEmptyText
        else
            sJournalHeader:Show()
            sJournalSubline:Show()
            sJournalEmptyTitle:Hide()
            sJournalEmptyText:Hide()
        end

        -- Hide unused journal entries
        for i = journalIdx + 1, #sJournalEntries do
            sJournalEntries[i].title:Hide()
            sJournalEntries[i].body:Hide()
            if sJournalEntries[i].voice then sJournalEntries[i].voice:Hide() end
        end
        Voice.UpdateButtons()

        local journalBottomEl = lastAnchor
        -- Set scroll height
        C_Timer.After(0, function()
            local bot = journalBottomEl:GetBottom()
            local top = detailChild:GetTop()
            if bot and top then
                detailChild:SetHeight(math.max(top - bot + 40, 400))
            else
                detailChild:SetHeight(500)
            end
        end)
end

