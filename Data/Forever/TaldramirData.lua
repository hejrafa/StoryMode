local addonName, SM = ...

-- =============================================================================
-- WoW Forever: The Whispering Wood
-- Taldramir, the Whispering Wood: Forever's healer legendary, a staff for
-- priests, shamans and druids, from a twisted bough of the World Tree.
-- =============================================================================
--
-- Only the first steps are known so far (2026-12-11). Wowhead's walkthrough
-- (guide 35430) is datamined from hotfixes, with every main step's quest
-- "TBD"; the quests below are the ones Wowhead and the client's QuestV2 table
-- know by ID:
--   Whispers of Power (94862): "Travel to Moonglade and speak with Elaren
--   Stargrove, located near the Stormrage Barrow Dens." The guide starts the
--   questline with the Twisted Bough of the World Tree (item 266151), which
--   Nythus the Dreambound drops in Hyjal Summit; read here as the item that
--   starts this quest.
--   Saturated Power (94859): "Recover the Seed of the World Tree from the
--   bottom of the well beneath Nordrassil atop Mount Hyjal." Giver unknown,
--   and so is its place against Whispers of Power, so it waits for nothing.
--   Letter of Recommendation: Alchemy (95356, from item 268605, Alchemy 300)
--   > Where the Water Runs Green (95035, Master Mycologist Shurome at the
--   Emerald Sanctuary): the alchemist's vessel. Letter of Recommendation:
--   Tailoring (95361, from item 268610, Tailoring 300): the tailor's. The
--   other four letters' quests aren't known yet.
-- The healers' steps are for the three classes that can use the staff; the
-- crafters' steps (a chapter for each craft) are for anyone with the profession,
-- whatever their class: the letters' quests want Alchemy or Tailoring 300,
-- so crafters make the vessels for a healer. A character who is neither a
-- healer nor such a crafter gets no story.
-- Add the rest (the Barrow Dens, Elune's light, Archimonde's Fall, the six
-- vessels, the ritual, the Wild King) once players have found its quests.

local HEALERS = { "PRIEST", "SHAMAN", "DRUID" }

SM.ForeverTaldramirData = {
    title = "The Whispering Wood",
    description = "Taldramir, the Whispering Wood, is a legendary staff grown from a twisted bough of the World Tree, and it answers only to priests, shamans and druids. Waking it takes a raid, a ritual, and master crafters of six different trades.\n\nThe road to it is long, and only its first steps are mapped so far. It starts with a bough that whispers.",
    zone = "Mount Hyjal / Moonglade",
    expansion = "Classic",
    recommendedLevel = { min = 60, max = 60 },
    requiredLevel = 60,
    gameVersions = { forever = true },
    achievements = {},
    color = { 0.52, 0.80, 0.56 },
    icon = 7957679,  -- Taldramir, the Whispering Wood (item 266153)
    adventureCoverTexture = 7963779,  -- Kalimdor's loading screen: Hyjal Summit has none in the client yet
    adventureCoverTexCoords = { 0, 1, 0.1592, 0.8408 },  -- the picture, between its transparent bands
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 94862, name = "Whispers of Power", location = "inside Hyjal Summit, Mount Hyjal", gameVersions = { forever = true } },
    startMapID = 2482,
    startX = 0.8900,
    startY = 0.3200,

    npcLocations = {
        ["Master Mycologist Shurome"] = { mapID = 1448, x = 0.5150, y = 0.8200, location = "Emerald Sanctuary, Felwood" },
    },

    npcDisplayIDs = {
        -- From Wowhead's WoW Forever data.
        ["Master Mycologist Shurome"] = 141677,
    },

    chapters = {
        {
            chapter = "The Whispering Bough",
            summary = "Deep in Hyjal Summit, Nythus the Dreambound carries a twisted bough of the World Tree, and the bough whispers. It wants you in Moonglade, with Elaren Stargrove of the Cenarion Circle, near the Stormrage Barrow Dens. A seed of the World Tree waits at the bottom of the well beneath Nordrassil, too.",
            recap = "When the fight with Nythus the Dreambound was over, he was still breathing and I was holding a bough of the World Tree, twisted and dark. It whispered. Not in words, exactly, but it knew where it wanted to go: Moonglade, to Elaren Stargrove of the Cenarion Circle, who keeps watch near the Stormrage Barrow Dens.\n\nThe bough wasn't the only piece. A seed of the World Tree lay at the bottom of the well beneath Nordrassil, soaking in its waters for longer than anyone could say, so I went down after it. It's a long way to the bottom of that well.\n\nNobody has told me yet what comes next. The bough might have. It's still whispering.",
            quests = {
                { id = 94862, name = "Whispers of Power", startItem = 266151, location = "inside Hyjal Summit, Mount Hyjal", mapID = 2482, x = 0.8900, y = 0.3200, class = HEALERS, gameVersions = { forever = true } },
                { id = 94859, name = "Saturated Power", location = "the well beneath Nordrassil, Mount Hyjal", class = HEALERS, parallel = true, gameVersions = { forever = true } },
            },
        },
        {
            -- One chapter per craft, for crafters of any class: each letter
            -- starts its profession's vessel, and the chapter hides from
            -- characters without the profession.
            chapter = "The Alchemist's Vessel",
            summary = "The ritual that wakes the staff needs six vessels, each from a different craft, and the alchemist's is yours to make. The Cenarion Circle has written you a letter of recommendation. Take it to Master Mycologist Shurome at the Emerald Sanctuary in Felwood.",
            recap = "The ritual needs six vessels, each the work of a different craft, and the alchemist's is a Vessel of Transmutation. The Cenarion Circle's own alchemist had no time to teach me how to make one, so I got a letter of recommendation instead. It opens with \"To Whom it May Concern,\" which tells you how sure they were that anyone would take me.\n\nIt turned out to concern Master Mycologist Shurome, at the Emerald Sanctuary in Felwood, who wouldn't discuss a thing until I'd filled a flask at Jaedenar's corrupted moonwell. What I brought back was green, and it was not water.\n\nSome masters ask for references. Shurome asked for sludge.",
            quests = {
                { id = 95356, name = "Letter of Recommendation: Alchemy", startItem = 268605, profession = 171, gameVersions = { forever = true } },
                { id = 95035, name = "Where the Water Runs Green", npc = "Master Mycologist Shurome", profession = 171, afterQuest = 95356, gameVersions = { forever = true } },
            },
        },
        {
            chapter = "The Tailor's Vessel",
            summary = "The ritual that wakes the staff needs six vessels, each from a different craft, and the tailor's is yours to make. The Cenarion Circle has written you a letter of recommendation. What it doesn't say is which master tailor to show it to.",
            recap = "The ritual needs six vessels, each the work of a different craft, and the tailor's is a Vessel of Veiling. I've sewn robes, bags and one hat I don't discuss. Nobody had ever asked me for a vessel.\n\nThe Cenarion Circle wrote me a letter of recommendation, and I went looking for a master tailor willing to read it. Masters of any craft are busy people, and most of them start saying so before you've sat down.\n\nThe letter did its work in the end. I still couldn't tell you what a Vessel of Veiling is for. But somebody has agreed to show me how it's made.",
            quests = {
                { id = 95361, name = "Letter of Recommendation: Tailoring", startItem = 268610, profession = 197, parallel = true, gameVersions = { forever = true } },
            },
        },
    },
}
