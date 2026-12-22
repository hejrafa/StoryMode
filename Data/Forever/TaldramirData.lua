local addonName, SM = ...

-- =============================================================================
-- WoW Forever: The Whispering Wood
-- Taldramir, the Whispering Wood: Forever's healer legendary, a staff for
-- priests, shamans and druids, from a twisted bough of the World Tree.
-- =============================================================================
--
-- First written on 2026-12-11 from the first steps, extended on 2026-12-22
-- from Wowhead's walkthrough (guide 35430, updated 2026-12-13), whose main
-- steps are datamined and partly "TBD", and the quests Wowhead knows by ID:
--   The bough: the Twisted Bough of the World Tree (item 266151), which
--   Nythus the Dreambound drops in Hyjal Summit. Wielding it, Noruu at the
--   Summit of Eternity gives Saturated Power (94859: "Recover the Seed of the
--   World Tree from the bottom of the well beneath Nordrassil") and then
--   Whispers of Power (94862), to Elaren Stargrove in Moonglade. Wowhead has
--   Noruu ending the first and starting the second.
--   The Stormrage Barrow Dens: Communing with Dreamers (94874, Elaren) >
--   The Cloud of Darkness (95073, Zavirax, who overheard) > Sharing
--   Knowledge (94916, back to Elaren) > The Bookworm (94922, to Umber in
--   Nighthaven) > The Book Thief (95013, from Umber, back to Elaren) > Make a
--   Deal (95249, Elaren's Ritual Notes, handed in at the Azeroth Commerce
--   Authority or Durotar Supply and Logistics, whose craft vendors give the
--   letters). The guide warns this order may be off.
--   Archimonde's shadow: Undying Leaves (94915, Zavirax), the raid branch,
--   where players are stuck so far. Archimonde's Fall, a solo fight, comes
--   after it, but no quest for it is known.
--   The vessels: a letter of recommendation for each craft (95356 Alchemy,
--   95357 Blacksmithing, 95358 Enchanting, 95359 Engineering, 95360
--   Leatherworking, 95361 Tailoring; items 268605-268610, Bind on Equip),
--   each asking a master for a vessel and unlocking its recipe. Only
--   alchemy's next quest is known: Where the Water Runs Green (95035,
--   Master Mycologist Shurome at the Emerald Sanctuary). The masters come
--   from the guide: Igthar Forgefury (Blackrock Mountain), Naia Moonsong
--   (the Hidden Grove, Winterspring), Kaylaena Springwhisper (Mount Hyjal,
--   then J.D. Collie in Un'Goro) and Or'kug (the Burning Steppes). Wowhead's
--   tailoring master is a placeholder ("DNT Tailoring Master").
-- The healers' steps are for the three classes that can use the staff; the
-- crafters' steps (a chapter for each craft) are for anyone with the profession,
-- whatever their class: the letters' quests want the craft at 300, so
-- crafters make the vessels for a healer. A character who is neither a
-- healer nor such a crafter gets no story.
-- Add the rest (Archimonde's Fall, the vessels' quests, the ritual in the
-- Barrow Dens, the Wild King) once players have found its quests.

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
    adventureCoverTexture = 7963778,  -- Hyjal Summit's loading screen: Nordrassil above the summit
    adventureCoverTexCoords = { 0, 1, 0.1592, 0.8408 },  -- the picture, between its transparent bands
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 94859, name = "Saturated Power", npc = "Noruu", location = "Summit of Eternity, Mount Hyjal", gameVersions = { forever = true } },
    startMapID = 2482,
    startX = 0.6880,
    startY = 0.5040,

    npcLocations = {
        ["Noruu"] = { mapID = 2482, x = 0.6880, y = 0.5040, location = "Summit of Eternity, Mount Hyjal" },
        ["Elaren Stargrove"] = { mapID = 1450, x = 0.6680, y = 0.5940, location = "the Stormrage Barrow Dens, Moonglade" },
        ["Zavirax"] = { mapID = 1450, x = 0.6680, y = 0.6460, location = "south of the Stormrage Barrow Dens, Moonglade" },
        ["Umber"] = { mapID = 1450, x = 0.4480, y = 0.3540, location = "Nighthaven, Moonglade" },
        ["Master Mycologist Shurome"] = { mapID = 1448, x = 0.5150, y = 0.8200, location = "Emerald Sanctuary, Felwood" },
    },

    npcDisplayIDs = {
        -- From Wowhead's WoW Forever data.
        ["Noruu"] = 141184,
        ["Elaren Stargrove"] = 141187,
        ["Zavirax"] = 2875,
        ["Umber"] = 11893,
        ["Master Mycologist Shurome"] = 141677,
    },

    chapters = {
        {
            chapter = "The Whispering Bough",
            summary = "Deep in Hyjal Summit, Nythus the Dreambound carries a twisted bough of the World Tree, and the bough whispers. It wants you in Moonglade, with Elaren Stargrove of the Cenarion Circle. There's a seed, too, at the bottom of the well beneath Nordrassil.",
            recap = "When the fight with Nythus the Dreambound was over, he was still breathing and I was holding a bough of the World Tree, twisted and dark. It whispered. Not in words, exactly, but it knew where it wanted to go: Moonglade, to Elaren Stargrove of the Cenarion Circle, who keeps watch near the Stormrage Barrow Dens.\n\nThe bough wasn't the only piece. A seed of the World Tree lay at the bottom of the well beneath Nordrassil, soaking in its waters for longer than anyone could say, so I went down after it. It's a long way to the bottom of that well.\n\nNoruu, waiting at the Summit of Eternity, wanted the seed before anything else. Only then was I sent on to Moonglade, which is where the bough had wanted to go all along.",
            quests = {
                { item = 266151, name = "Twisted Bough of the World Tree", location = "inside Hyjal Summit, Mount Hyjal", mapID = 2482, x = 0.8900, y = 0.3200, instance = "raid", class = HEALERS, objective = "Defeat Nythus the Dreambound in Hyjal Summit and loot the Twisted Bough of the World Tree. Equip it before you go on.", gameVersions = { forever = true } },
                { id = 94859, name = "Saturated Power", npc = "Noruu", class = HEALERS, gameVersions = { forever = true } },
                { id = 94862, name = "Whispers of Power", npc = "Noruu", class = HEALERS, gameVersions = { forever = true } },
            },
        },
        {
            chapter = "The Stormrage Barrow Dens",
            summary = "Elaren Stargrove keeps watch over the Stormrage Barrow Dens, where druids lie dreaming, and thinks the bough can reach them. Commune with the sleepers, but don't try to wake them. Someone else is listening, too.",
            recap = "Elaren Stargrove thought the bough could reach the druids dreaming in the Stormrage Barrow Dens, and told me firmly not to try to wake them. So I only listened, and five sleepers had something to tell me.\n\nI wasn't the only one listening. Zavirax had overheard us and followed me in, and wanted a word about the darkness in the bough. Elaren, meanwhile, needed a book for the ritual, Wisp Rituals and You. Umber in Nighthaven had lent it to a child who turned out to be an imp, and getting it back meant clearing spores off the little thief until it held still long enough to be robbed.\n\nWith the book in hand, Elaren drew up a plan. The plan turned out to be a shopping list, and most of it is for crafters.",
            quests = {
                { id = 94874, name = "Communing with Dreamers", npc = "Elaren Stargrove", class = HEALERS, gameVersions = { forever = true } },
                { id = 95073, name = "The Cloud of Darkness", npc = "Zavirax", class = HEALERS, gameVersions = { forever = true } },
                { id = 94916, name = "Sharing Knowledge", npc = "Zavirax", class = HEALERS, gameVersions = { forever = true } },
                { id = 94922, name = "The Bookworm", npc = "Elaren Stargrove", class = HEALERS, gameVersions = { forever = true } },
                { id = 95013, name = "The Book Thief", npc = "Umber", class = HEALERS, gameVersions = { forever = true } },
                { id = 95249, name = "Make a Deal", npc = "Elaren Stargrove", class = HEALERS, gameVersions = { forever = true } },
            },
        },
        {
            -- The raid branch: Zavirax wants the bough cleansed of Archimonde
            -- before anything else. What follows Undying Leaves isn't known.
            chapter = "Archimonde's Shadow",
            summary = "Zavirax says the bough is worth nothing while Archimonde still haunts it, and that cleansing it will put you in harm's way. It starts with leaves that never wither, gathered in Hyjal Summit.",
            recap = "Zavirax didn't soften it: as long as Archimonde haunted the bough, my plans for it were worth nothing. Cleansing it meant putting myself in harm's way, and it started with twenty-five Undying Leaves from Hyjal Summit.\n\nI brought them back. What Zavirax means to do with them, I haven't been told. I suspect Archimonde will find out first.",
            quests = {
                { id = 94915, name = "Undying Leaves", npc = "Zavirax", instance = "raid", class = HEALERS, gameVersions = { forever = true } },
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
            chapter = "The Blacksmith's Vessel",
            summary = "The ritual that wakes the staff needs six vessels, each from a different craft, and the blacksmith's is yours to make. The Cenarion Circle has written you a letter of recommendation. Take it to Igthar Forgefury in Blackrock Mountain.",
            recap = "The ritual needs six vessels, each the work of a different craft, and the blacksmith's is a Vessel of Binding. The Cenarion Circle wrote me a letter of recommendation, addressed to whom it may concern.\n\nIn Blackrock Mountain, it concerned Igthar Forgefury, who read it, looked my hands over, and said the vessel would take Dark Iron. Down there, most things do.",
            quests = {
                { id = 95357, name = "Letter of Recommendation: Blacksmithing", startItem = 268606, profession = 164, parallel = true, gameVersions = { forever = true } },
            },
        },
        {
            chapter = "The Enchanter's Vessel",
            summary = "The ritual that wakes the staff needs six vessels, each from a different craft, and the enchanter's is yours to make. The Cenarion Circle has written you a letter of recommendation. Take it to Naia Moonsong in the Hidden Grove, in Winterspring.",
            recap = "The ritual needs six vessels, each the work of a different craft, and the enchanter's is a Vessel of Resonance. The Cenarion Circle wrote me a letter of recommendation, addressed to whom it may concern.\n\nIt concerned Naia Moonsong, in the Hidden Grove in Winterspring, which is far enough from anywhere that only a letter would find it. Naia read it under the trees and agreed to show me what the vessel takes.",
            quests = {
                { id = 95358, name = "Letter of Recommendation: Enchanting", startItem = 268607, profession = 333, parallel = true, gameVersions = { forever = true } },
            },
        },
        {
            chapter = "The Engineer's Vessel",
            summary = "The ritual that wakes the staff needs six vessels, each from a different craft, and the engineer's is yours to make. The Cenarion Circle has written you a letter of recommendation. Take it to Kaylaena Springwhisper in Mount Hyjal.",
            recap = "The ritual needs six vessels, each the work of a different craft, and the engineer's is a Vessel of Convergence. The Cenarion Circle wrote me a letter of recommendation, addressed to whom it may concern.\n\nIt concerned Kaylaena Springwhisper in Mount Hyjal, who read it, looked at me, and started talking about power crystals. Before this is over, I'm told, I'll need J.D. Collie in Un'Goro too. Engineering is never just one workshop.",
            quests = {
                { id = 95359, name = "Letter of Recommendation: Engineering", startItem = 268608, profession = 202, parallel = true, gameVersions = { forever = true } },
            },
        },
        {
            chapter = "The Leatherworker's Vessel",
            summary = "The ritual that wakes the staff needs six vessels, each from a different craft, and the leatherworker's is yours to make. The Cenarion Circle has written you a letter of recommendation. Take it to Or'kug in the Burning Steppes.",
            recap = "The ritual needs six vessels, each the work of a different craft, and the leatherworker's is a Vessel of Renewal. The Cenarion Circle wrote me a letter of recommendation, addressed to whom it may concern.\n\nIn the Burning Steppes, it concerned Or'kug, who read it and wanted to talk about drums. Whatever a Vessel of Renewal is, it seems to start with a hide and a great deal of noise.",
            quests = {
                { id = 95360, name = "Letter of Recommendation: Leatherworking", startItem = 268609, profession = 165, parallel = true, gameVersions = { forever = true } },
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
