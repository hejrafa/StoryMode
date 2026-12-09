local _, SM = ...

-- ── The reading's volumes ───────────────────────────────────────────────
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
-- The journal's reading (ReadAloud.lua) asks for them through
-- SM.ReadingVolumes.
local Volumes = {}
SM.ReadingVolumes = Volumes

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

-- The Dialog channel at volume (0.1 to 1) while recordings play.
function Volumes.SetDialog(volume)
    HoldVolume(DIALOG_VOLUME, volume)
end

-- Puts the Dialog channel back to the player's level at once.
function Volumes.RestoreDialog()
    RestoreVolume(DIALOG_VOLUME)
end

-- Whether the reading holds the Dialog channel at a volume of its own.
function Volumes.IsDialogHeld()
    return lowered[DIALOG_VOLUME] ~= nil
end

-- Fades the music, ambience and sound effects down to their shares of the
-- player's levels.
function Volumes.LowerOthers()
    for cvar, share in pairs(OTHER_SOUNDS) do
        HoldVolume(cvar, function(original) return original * share end, FADE_DOWN)
    end
end

-- Fades them back up to the player's levels.
function Volumes.RestoreOthers()
    for cvar in pairs(OTHER_SOUNDS) do RestoreVolume(cvar, FADE_UP) end
end

-- Puts every volume back: at once, or with fade the other sounds fading up.
Volumes.RestoreAll = RestoreVolumes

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
