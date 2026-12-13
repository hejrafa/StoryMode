local addonName, SM = ...

-- =============================================================================
-- WoW Forever: The Shaper's Terrace
-- Titan ruins open on the hill of Un'Goro's northern pylon, and the crater's
-- raptors have moved in. The Explorers' League wants its dig site back; the
-- Horde's scholars want the ruins' crystals.
-- =============================================================================
--
-- Givers and texts, from Wowhead's WoW Forever quest pages and its Shaper's
-- Terrace guide: Curator Thorius in Ironforge gives Panic at the Digsite
-- (95924) and Mapping the Way Forward (95925); Digestible Research (95790) is
-- picked up inside, at the start of the dungeon, and handed in to Thorius.
-- Master Apothecary Faranell gives The Dark Crystal (95926), Chemist Fuely
-- Essence of Seeping Slimes (97049), and Mayena Earthseeker on Skywatcher
-- Plateau, Mulgore, Crystalline Elements (95928). None of them needs another
-- first. Pix Xizzix's In Demand - Titan Relics (96088) asks for one relic from
-- each of three dungeons, this one among them, so it's optional on both sides.
-- Mayena's spot is Wowhead Forever's (34.8, 22.0), turned back into the
-- Classic Era Mulgore frame (foreverRedrawnMaps in Code/Core/Compatibility.lua).

SM.ForeverShapersTerraceData = {
    title = "The Shaper's Terrace",
    description = "On the hill of the northern pylon above Marshal's Refuge, in Un'Goro Crater, old titan ruins have opened, and the crater's beasts got there first. Scholars in the capitals already want what's inside.\n\nIt's a dungeon, a big one. Take a few friends along.",
    descriptionAlliance = "Curator Thorius of the Explorers' League has news from Un'Goro Crater: the titan ruins there are open, and it's the discovery of a lifetime. It would be, if beasts hadn't overrun the dig site and the League's first team hadn't run into trouble.\n\nThe ruins are called the Shaper's Terrace, on the hill of the northern pylon above Marshal's Refuge. Take a few friends along.",
    descriptionHorde = "Word of strange crystals in Un'Goro Crater has reached the Horde. In the Undercity, the Royal Apothecary Society wants a piece of one said to drain the elements around it, or maybe life itself. In Mulgore, Mayena Earthseeker wants crystals said to hold the elements within them.\n\nThey all come from the Shaper's Terrace, titan ruins on the hill of the northern pylon above Marshal's Refuge. Take a few friends along.",
    zone = "Un'Goro Crater / The Shaper's Terrace",
    zoneByFaction = {
        Alliance = "Ironforge / Un'Goro Crater / The Shaper's Terrace",
        Horde = "Undercity / Mulgore / Un'Goro Crater / The Shaper's Terrace",
    },
    expansion = "Classic",
    recommendedLevel = { min = 57, max = 60 },
    requiredLevel = 55,
    gameVersions = { forever = true },
    achievements = {},
    color = { 0.42, 0.62, 0.56 },
    icon = 254882,  -- Freya's Sigil's icon
    adventureCoverTexture = 7963783,  -- the Shaper's Terrace's loading screen
    adventureCoverTexCoords = { 0, 1, 0.1592, 0.8408 },  -- the picture, between its transparent bands
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 95924, name = "Panic at the Digsite", npc = "Curator Thorius", location = "the Hall of Explorers, Ironforge", faction = "Alliance", gameVersions = { forever = true } },
    startMapID = 1455,
    startX = 0.7280,
    startY = 0.1680,

    npcLocations = {
        -- Alliance
        ["Curator Thorius"] = { mapID = 1455, x = 0.7280, y = 0.1680, location = "the Hall of Explorers, Ironforge" },
        -- Horde
        ["Master Apothecary Faranell"] = { mapID = 1458, x = 0.4860, y = 0.6960, location = "the Apothecarium, Undercity" },
        ["Chemist Fuely"] = { mapID = 1458, x = 0.4750, y = 0.7270, location = "the Apothecarium, Undercity" },
        ["Mayena Earthseeker"] = { mapID = 1412, x = 0.3329, y = 0.1059, location = "Skywatcher Plateau, Mulgore" },
        -- Both
        ["Pix Xizzix"] = { mapID = 1434, x = 0.2840, y = 0.7580, location = "Booty Bay, Stranglethorn Vale" },
    },

    npcDisplayIDs = {
        -- Quest givers' models from the cmangos Classic database.
        ["Curator Thorius"] = 7769,
        ["Master Apothecary Faranell"] = 1680,
        ["Chemist Fuely"] = 9353,
        -- Quest givers' models from Wowhead's WoW Forever data.
        ["Mayena Earthseeker"] = 143715,
        ["Pix Xizzix"] = 121329,
    },

    chapterIcons = {
        ["Discovery of a Lifetime"] = 134330,  -- the Partially Digested Journal Page's icon
        ["The Achromatic Crystal"] = 1033183,  -- the Drained Crystal Fragment's icon
    },

    chapters = {
        {
            chapter = "Discovery of a Lifetime",
            faction = "Alliance",
            summary = "Curator Thorius in the Hall of Explorers, Ironforge, says the Explorers' League has made the discovery of a lifetime in Un'Goro Crater. Beasts have overrun the dig site, though, and the first team ran into trouble. Gather a group and go see.",
            recap = "Curator Thorius runs the museum in the Hall of Explorers, and that day the curator could barely stand still. Titan ruins had opened in Un'Goro, the discovery of a lifetime, and the crater's beasts had overrun the League's dig site.\n\nSo my friends and I went in and made the camp safe again, and I filled in the League's map along the way, since its own team had run into trouble. Just inside, I found an explorer's field journal, torn to shreds. Raptors had chewed it. Its owner hadn't come back. I gathered up all fifteen pages anyway, every one of them soggy.\n\nThorius was thrilled with that journal until the smell reached him. Knowledge is knowledge, he decided, and put it in a corner to air out. The map went over better. He liked my drawings enough to talk about hiring me as a cartographer.",
            quests = {
                { id = 95924, name = "Panic at the Digsite", npc = "Curator Thorius", faction = "Alliance", instance = "dungeon", gameVersions = { forever = true } },
                { id = 95925, name = "Mapping the Way Forward", npc = "Curator Thorius", faction = "Alliance", instance = "dungeon", parallel = true, gameVersions = { forever = true } },
                -- Picked up inside, at the start of the dungeon; the entrance is on the
                -- hill of the Northern Crystal Pylon.
                { id = 95790, name = "Digestible Research", location = "the start of the Shaper's Terrace", mapID = 1449, x = 0.5650, y = 0.1240, faction = "Alliance", instance = "dungeon", parallel = true, gameVersions = { forever = true } },
                { id = 96088, name = "In Demand - Titan Relics", npc = "Pix Xizzix", optional = true, parallel = true, gameVersions = { forever = true }, recap = "Pix Xizzix in Booty Bay was buying relics for some researchers from Dalaran, the sort of relics that sit in tricky spots: Ysera's Tear from the Sunken Temple, a Mark of Xavius from Blackmaw Hold, and Freya's Sigil, which Nanaya guarded at the end of the Shaper's Terrace. Pix's buyers would pay well. Pix paid me with a satchel." },
            },
        },
        {
            chapter = "The Achromatic Crystal",
            faction = "Horde",
            summary = "Master Apothecary Faranell in the Undercity's Apothecarium wants a piece of a colorless crystal in Un'Goro's Shaper's Terrace, said to drain the elements around it. Chemist Fuely wants slime from its pools, and Mayena Earthseeker in Mulgore wants crystals of every color.",
            recap = "So there's a crystal in Un'Goro that drains the elements out of everything around it. Or the life out of everything around it. Master Apothecary Faranell's report couldn't say which, and Faranell wanted a piece either way. Just think of the applications, I was told.\n\nThe ruins it sits in are called the Shaper's Terrace, and they were full of raptors. One of Mayena Earthseeker's fellows had reported elemental raptors there, which Mayena, in all those years, had never seen. Mayena wanted four crystals, one of each color: a hot one, a wet one, one with a tiny storm inside, and one that makes grass grow wherever you drop it.\n\nChemist Fuely only wanted slime from the pools by the colorless crystal. It made rotted skin look less withered, though still rotted. Fuely was delighted, paid me and waved me out the door.",
            quests = {
                { id = 95926, name = "The Dark Crystal", npc = "Master Apothecary Faranell", faction = "Horde", instance = "dungeon", gameVersions = { forever = true } },
                { id = 97049, name = "Essence of Seeping Slimes", npc = "Chemist Fuely", faction = "Horde", instance = "dungeon", parallel = true, gameVersions = { forever = true } },
                { id = 95928, name = "Crystalline Elements", npc = "Mayena Earthseeker", faction = "Horde", instance = "dungeon", parallel = true, gameVersions = { forever = true } },
                { id = 96088, name = "In Demand - Titan Relics", npc = "Pix Xizzix", optional = true, parallel = true, gameVersions = { forever = true }, recap = "Pix Xizzix in Booty Bay was buying relics for some researchers from Dalaran, the sort of relics that sit in tricky spots: Ysera's Tear from the Sunken Temple, a Mark of Xavius from Blackmaw Hold, and Freya's Sigil, which Nanaya guarded at the end of the Shaper's Terrace. Pix's buyers would pay well. Pix paid me with a satchel." },
            },
        },
    },
}
