local addonName, SM = ...

-- =============================================================================
-- WoW Forever: Mechanical Romance
-- A mech washed up on Land's End Beach, the D.E.L.T.A. oil rig out past the
-- Tanaris lighthouse, and its mad doctor's borrowed book of formulas. Both
-- factions, level 55 and up. Season of Discovery's warrior chain for the
-- Shockwave rune, open to every class on Forever since 1.60.1.
-- =============================================================================
--
-- Chain, from Wowhead's WoW Forever pages and its news post of the chain
-- ("Earn a Free 16-Slot Bag from a Former SoD Questline"):
--   Beach Bot (84135) and Mechanical Romance (84137) start at the Half-Buried
--   Mech on Land's End Beach (/way 59.2 91.5). The Guided Buoyancy Accelerant
--   lets the player swim past the lighthouse, through the deep-water fatigue,
--   to Sebastian Jurgens' island > Frosty Favors (84138, Jurgens) > Red Bag
--   Blues (84146, Nami in Everlook; the Red Bag lies at a poachers' camp in
--   northern Burning Steppes, /way 53.0 24.8, up the mountain from /way 59
--   29) > Poacher's Den (84211, the Red Bag: parts from Blackrock Bootleggers
--   and Sulfuron Smugglers) > Bookin' it Back (84212, Nami) > Rift Away
--   (84213, Jurgens: his teleporter sends the player to Westfall or Tirisfal
--   Glades, and his demonstration summons Harvest Golem V000-A, a level 62
--   elite with over 200,000 health; its Mech Arm holds the rewards).
-- Jurgens' island is past the edge of the Tanaris map, so his place on the
-- map is the beach the swim starts from.

SM.ForeverMechanicalRomanceData = {
    title = "Mechanical Romance",
    description = "On Land's End Beach, at the southern tip of Tanaris, a strange mech lies half-buried in the sand. Nobody in Gadgetzan built it. A label on its side says it belongs to D.E.L.T.A., the Deepsea Exploration and Liquefaction Technologies Alliance, whoever they are.\n\nOut past the breakers stands a lighthouse, and somewhere beyond it, an oil rig. Someone out there is working on something big, and could use an earnest intern.",
    zone = "Tanaris / Winterspring / Burning Steppes",
    expansion = "Classic",
    recommendedLevel = { min = 55, max = 62 },
    requiredLevel = 55,
    gameVersions = { forever = true },
    achievements = {},
    color = { 0.36, 0.62, 0.70 },
    icon = 134731,  -- the Guided Buoyancy Accelerant
    adventureCoverTexture = 7963779,  -- Kalimdor's loading screen: Tanaris's coast has none of its own
    adventureCoverTexCoords = { 0, 1, 0.1592, 0.8408 },  -- the picture, between its transparent bands
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 84135, name = "Beach Bot", npc = "Half-Buried Mech", location = "Land's End Beach, Tanaris", gameVersions = { forever = true } },
    startMapID = 1446,
    startX = 0.5920,
    startY = 0.9150,

    npcLocations = {
        ["Half-Buried Mech"] = { mapID = 1446, x = 0.5920, y = 0.9150, location = "Land's End Beach, Tanaris" },
        ["Sebastian Jurgens"] = { mapID = 1446, x = 0.5920, y = 0.9150, location = "the D.E.L.T.A. oil rig, out to sea past the lighthouse off Land's End Beach, Tanaris" },
        ["Nami"] = { mapID = 1452, x = 0.6120, y = 0.3700, location = "Everlook, Winterspring" },
        ["Red Bag"] = { mapID = 1428, x = 0.5300, y = 0.2480, location = "a poachers' camp in the hills of northern Burning Steppes" },
    },

    npcDisplayIDs = {
        -- From Wowhead's WoW Forever data.
        ["Sebastian Jurgens"] = 121807,
        ["Nami"] = 121863,
    },

    chapterIcons = {
        ["Property of D.E.L.T.A."] = 134731,  -- the Guided Buoyancy Accelerant
        ["The Book Situation"] = 133623,  -- a red bag
        ["Rift Away"] = 133740,  -- Fantastic Inventions
    },

    chapters = {
        {
            chapter = "Property of D.E.L.T.A.",
            summary = "On Land's End Beach, at the southern tip of Tanaris, a strange mech lies half-buried in the sand, with a small compartment you might be able to knock open. What's inside is meant for the sea. Drink it and swim for the lighthouse, then keep going, past where the deep water starts to wear you down, toward the island on the horizon.",
            recap = "Down on Land's End Beach, at the very bottom of Tanaris, a mech was lying in the surf like a beached whale with rivets. A plate on its side read \"Property of D.E.L.T.A.: Deepsea Exploration and Liquefaction Technologies Alliance,\" which explained nothing. I knocked a few parts loose with a rock until a small compartment gave up a vial.\n\nThe vial smelled like fruit punch with ambitions. I drank it anyway and swam for the lighthouse, then past it, out to where the sea starts pulling the strength out of your arms, until an island and an oil rig came up out of the haze.\n\nSomeone on the rig was waving at me and shouting that I'd made it. That was Sebastian Jurgens, the chief engineer, founder and lead researcher of D.E.L.T.A. He told me not to mind the spilled oil. It was perfectly harmless, he said, and the fish love it.",
            quests = {
                { id = 84135, name = "Beach Bot", npc = "Half-Buried Mech", gameVersions = { forever = true } },
                { id = 84137, name = "Mechanical Romance", npc = "Half-Buried Mech", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "The Book Situation",
            summary = "Sebastian Jurgens is nearly done building a device that finds resource-rich dimensions. What he still needs is a book of arcane formulas he lent to an old colleague, Nami, who works in Everlook, Winterspring. She may want a favor before she gives it back.",
            recap = "Jurgens was building a device to find resource-rich dimensions, and he was one book short of finishing it. He'd lent a book of arcane formulas to an old colleague, and if I fetched it, he promised, I'd be credited as a published contributor. I've been paid in worse.\n\nThe colleague was Nami, in Everlook. The book was safely hidden, she said, and it could stay hidden until she got something of hers back. Her red bag of electro-optics tools had gone over the side in a zeppelin accident above the Burning Steppes, somewhere among the orcs, ogres and poachers.\n\nI found the bag at a poachers' camp up in the northern hills, nearly empty. The Blackrock Bootleggers and Sulfuron Smugglers in the camp had the rest of its contents, and they didn't give them up quietly. I brought Nami every hampler and flange I could find, and she handed over Jurgens' book, Fantastic Inventions. The bag itself I kept. Nobody asked for it back.",
            quests = {
                { id = 84138, name = "Frosty Favors", npc = "Sebastian Jurgens", gameVersions = { forever = true }, afterQuest = 84137 },
                { id = 84146, name = "Red Bag Blues", npc = "Nami", gameVersions = { forever = true } },
                { id = 84211, name = "Poacher's Den", npc = "Red Bag", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "Rift Away",
            requiredLevel = 58,
            summary = "Take Fantastic Inventions back to Sebastian Jurgens on his oil rig off Tanaris. With the book in hand, his device is ready for a demonstration. Bring a healer and a friend or two: what answers his signal is very large and very angry.",
            recap = "Jurgens took his book back like a man reunited with a lost pet and wanted to start at once. His calculations had found two places with suitable geothermic bioflux energy. He led me below to his restabilizer, where a dented console door stuck, as it apparently always does, until the two of us forced it open. Then his teleporter sent me to one of those places, a long way from the sea, out among the farm fields.\n\nFrom there I sent the signal, and Jurgens folded the space between us and came through to meet me. He set up his demonstration with great ceremony: goggles on, transducer locked, history about to be made. Then his formulas turned out to disagree with what actually happened, and a harvest golem the size of a barn joined us.\n\nIt took everything we had to bring it down. Jurgens seemed pleased with the results anyway. Somewhere, I suspect, there's a paper being written about it, and if he keeps his word, my name will be in it.",
            quests = {
                { id = 84212, name = "Bookin' it Back", npc = "Nami", gameVersions = { forever = true }, afterQuest = 84211 },
                { id = 84213, name = "Rift Away", npc = "Sebastian Jurgens", gameVersions = { forever = true } },
            },
        },
    },
}
