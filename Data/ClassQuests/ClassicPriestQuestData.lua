local addonName, SM = ...

-- =============================================================================
-- Classic priest quests
-- Curated identity chains: iconic abilities, tools, weapons, and mounts.
-- =============================================================================

SM.ClassicPriestQuestData = {
    title = "Benediction",
    description = "A priest's training starts small: a first robe earned by tending a wounded guard, and prayers only your own people teach. Later, the Cenarion Circle needs a cure from the Sunken Temple.\n\nAnd if the Eye of Divinity ever comes into your possession, Eris Havenfire waits in the Eastern Plaguelands with a trial that asks for more than quick hands and bright prayers.",
    zone = "Molten Core / Eastern Plaguelands",
    zoneByFaction = {
        Alliance = "Stormwind / Molten Core / Eastern Plaguelands",
        Horde = "Undercity / Molten Core / Eastern Plaguelands",
    },
    -- Each race's first robe is near home; races without one start with
    -- Cenarion Aid in a capital.
    zoneByRace = {
        Human = "Elwynn Forest / Molten Core / Eastern Plaguelands",
        Dwarf = "Dun Morogh / Molten Core / Eastern Plaguelands",
        NightElf = "Teldrassil / Molten Core / Eastern Plaguelands",
        Troll = "Durotar / Molten Core / Eastern Plaguelands",
        Scourge = "Tirisfal Glades / Molten Core / Eastern Plaguelands",
    },
    expansion = "Classic",
    class = "PRIEST",
    gameVersions = { classicEra = true, tbc = true },
    color = { 1.00, 1.00, 1.00 },
    icon = 135940,
    adventureCoverTexture = 131851, -- Molten Core: source of the Eye of Divinity before the Benediction trial
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 7622, name = "The Balance of Light and Shadow", npc = "Eris Havenfire", mapID = 23, x = 0.2034, y = 0.1829, location = "Eris Havenfire, Eastern Plaguelands" },
    startMapID = 23,
    startX = 0.2034,
    startY = 0.1829,

    chapterIcons = {
        ["The Balance of Light and Shadow"] = 135939,
        ["A Priest's Robe"] = "Interface\\Icons\\inv_chest_cloth_04",  -- Friar's Robes of the Light
        ["A Prayer of Our Own"] = "Interface\\Icons\\spell_holy_restoration",  -- Desperate Prayer
        ["The Deeper Rites"] = "Interface\\Icons\\spell_holy_excorcism",  -- Fear Ward
        ["Blood of Morphaz"] = "Interface\\Icons\\inv_jewelry_necklace_11",  -- the Blessed Prayer Beads
    },

    npcDisplayIDs = {
        -- Quest givers' models from the cmangos Classic database.
        ["Priestess Anetta"] = 3344,
        ["Priestess Josetta"] = 1295,
        ["Branstock Khalder"] = 3401,
        ["Maxan Anvol"] = 3429,
        ["Shanda"] = 1733,
        ["Laurna Morninglight"] = 1708,
        ["Ken'jai"] = 4068,
        ["Tai'jin"] = 1897,
        ["Dark Cleric Duesten"] = 1579,
        ["Dark Cleric Beryl"] = 1602,
        ["Priestess Alathea"] = 11048,
        ["Brother Joshua"] = 3283,
        ["Toldren Deepiron"] = 3085,
        ["Astarii Starseeker"] = 2200,
        ["Zayus"] = 4690,
        ["Father Lankester"] = 2626,
        ["High Priestess Laurena"] = 1495,
        ["Aelthalyste"] = 10723,
        ["Ogtinc"] = 1012,
        ["Eris Havenfire"] = 14545,
    },

    chapters = {
        {
            -- Each race's first robe (level 5): a breadcrumb, then a wounded guard to heal.
            chapter = "A Priest's Robe",
            requiredLevel = 5,
            summary = "It's time you earned your first robes. Your teacher is sending you on to the next town, to a priest of your order who has a small test in mind for young healers.",
            recap = "My first robes weren't handed out for showing up. A guard had been hurt out on patrol, and my test was to find them, heal the wounds and lay a ward of fortitude on them so they'd last until the next scrape.\n\nIt was a small thing, a few prayers and a short walk. But the robe I got for it means the church counts me as one of its own now, and I wear it like that means something, because it does.",
            quests = {
                { id = 5623, name = "In Favor of the Light", npc = "Priestess Anetta", race = "Human", faction = "Alliance", mapID = 1429, x = 0.4980, y = 0.3940, location = "Priestess Anetta, Elwynn Forest" },
                { id = 5624, name = "Garments of the Light", npc = "Priestess Josetta", race = "Human", faction = "Alliance", mapID = 1429, x = 0.4340, y = 0.6560, location = "Priestess Josetta, Elwynn Forest" },
                { id = 5626, name = "In Favor of the Light", npc = "Branstock Khalder", race = "Dwarf", faction = "Alliance", mapID = 1426, x = 0.2860, y = 0.6640, location = "Branstock Khalder, Dun Morogh" },
                { id = 5625, name = "Garments of the Light", npc = "Maxan Anvol", race = "Dwarf", faction = "Alliance", mapID = 1426, x = 0.4720, y = 0.5220, location = "Maxan Anvol, Dun Morogh" },
                { id = 5622, name = "In Favor of Elune", npc = "Shanda", race = "NightElf", faction = "Alliance", mapID = 1438, x = 0.5920, y = 0.4040, location = "Shanda, Teldrassil" },
                { id = 5621, name = "Garments of the Moon", npc = "Laurna Morninglight", race = "NightElf", faction = "Alliance", mapID = 1438, x = 0.5540, y = 0.5680, location = "Laurna Morninglight, Teldrassil" },
                { id = 5649, name = "In Favor of Spirituality", npc = "Ken'jai", race = "Troll", faction = "Horde", mapID = 1411, x = 0.4240, y = 0.6880, location = "Ken'jai, Durotar" },
                { id = 5648, name = "Garments of Spirituality", npc = "Tai'jin", race = "Troll", faction = "Horde", mapID = 1411, x = 0.5420, y = 0.4280, location = "Tai'jin, Durotar" },
                { id = 5651, name = "In Favor of Darkness", npc = "Dark Cleric Duesten", race = "Scourge", faction = "Horde", mapID = 1420, x = 0.3100, y = 0.6600, location = "Dark Cleric Duesten, Tirisfal Glades" },
                { id = 5650, name = "Garments of Darkness", npc = "Dark Cleric Beryl", race = "Scourge", faction = "Horde", mapID = 1420, x = 0.6160, y = 0.5220, location = "Dark Cleric Beryl, Tirisfal Glades" },
            },
        },
        {
            -- Each race's own first spell (level 10). Every priest trainer sends
            -- the race's priests home with a quest of its own; any one of them
            -- counts (altIds).
            chapter = "A Prayer of Our Own",
            requiredLevel = 10,
            summary = "Every people has prayers of its own, and your elders want you home to learn yours. Wherever your travels have taken you, a priest of your people is waiting.",
            recap = "Somewhere out on the road a messenger found me: my own people's priests wanted me home. Not for a scolding, it turned out. Every people has a prayer of its own, one the others don't teach, and I was finally ready for mine.\n\nI went back, listened and learned it, along with a promise of tests later, which, with priests, there always are.",
            quests = {
                { id = 5637, altIds = { 5634, 5635, 5636, 5638, 5639 }, name = "Desperate Prayer", npc = "Priestess Josetta", race = "Human", faction = "Alliance", mapID = 1429, x = 0.4340, y = 0.6560, location = "Priestess Josetta, Elwynn Forest" },
                { id = 5635, altIds = { 5634, 5636, 5637, 5638, 5639 }, name = "Desperate Prayer", npc = "Maxan Anvol", race = "Dwarf", faction = "Alliance", mapID = 1426, x = 0.4720, y = 0.5220, location = "Maxan Anvol, Dun Morogh" },
                { id = 5629, altIds = { 5628, 5630, 5631, 5632, 5633 }, name = "Returning Home", npc = "Laurna Morninglight", race = "NightElf", faction = "Alliance", mapID = 1438, x = 0.5540, y = 0.5680, location = "Laurna Morninglight, Teldrassil" },
                { id = 5627, name = "Stars of Elune", npc = "Priestess Alathea", race = "NightElf", faction = "Alliance", mapID = 1457, x = 0.3920, y = 0.8100, location = "Priestess Alathea, Darnassus" },
                { id = 5655, altIds = { 5652, 5654, 5656, 5657 }, name = "Hex of Weakness", npc = "Tai'jin", race = "Troll", faction = "Horde", mapID = 1411, x = 0.5420, y = 0.4280, location = "Tai'jin, Durotar" },
                { id = 5663, altIds = { 5658, 5660, 5661, 5662 }, name = "Touch of Weakness", npc = "Dark Cleric Beryl", race = "Scourge", faction = "Horde", mapID = 1420, x = 0.6160, y = 0.5220, location = "Dark Cleric Beryl, Tirisfal Glades" },
            },
        },
        {
            -- Each race's own second spell (level 20), as the first: any one of its quests counts.
            chapter = "The Deeper Rites",
            requiredLevel = 20,
            summary = "Your elders have sent for you again, and this time the messengers are in more of a hurry. The next of your people's own teachings waits for a priest who has proven ready.",
            recap = "The second summons came quicker than the first, and the messengers seemed in more of a hurry. My people's teachers had watched me grow and decided I was ready for a deeper rite, one only our own learn.\n\nThe new prayer is no small thing, and I was told to practice it, because there will be tests later. I believe them, since so far there always have been.",
            quests = {
                { id = 5676, altIds = { 5677 }, name = "Arcane Feedback", npc = "Brother Joshua", race = "Human", faction = "Alliance", mapID = 1453, x = 0.3880, y = 0.2640, location = "Brother Joshua, Stormwind" },
                { id = 5645, altIds = { 5641, 5647 }, name = "A Lack of Fear", npc = "Toldren Deepiron", race = "Dwarf", faction = "Alliance", mapID = 1455, x = 0.2520, y = 0.1020, location = "Toldren Deepiron, Ironforge" },
                { id = 5674, altIds = { 5672, 5673, 5675 }, name = "Elune's Grace", npc = "Astarii Starseeker", race = "NightElf", faction = "Alliance", mapID = 1457, x = 0.3740, y = 0.8080, location = "Astarii Starseeker, Darnassus" },
                { id = 5680, altIds = { 5642, 5643 }, name = "Shadowguard", npc = "Zayus", race = "Troll", faction = "Horde", mapID = 1454, x = 0.3520, y = 0.8760, location = "Zayus, Orgrimmar" },
                { id = 5679, altIds = { 5644, 5646 }, name = "Devouring Plague", npc = "Father Lankester", race = "Scourge", faction = "Horde", mapID = 1458, x = 0.4940, y = 0.1540, location = "Father Lankester, Undercity" },
            },
        },
        {
            -- The priest's Sunken Temple quest: a salve for Felwood with Ogtinc of
            -- the Cenarion Circle. Any city's priest trainer passes on the call
            -- (High Priestess Laurena and Aelthalyste shown).
            chapter = "Blood of Morphaz",
            requiredLevel = 50,
            summary = "The Cenarion Circle needs help, and a priest's way is to help those in need. Your trainer sends you to Ogtinc, atop the cliffs northeast of the Ruins of Eldarath in Azshara.",
            recap = "Ogtinc of the Cenarion Circle needed a salve to heal what's left of Felwood: one part poison, two parts cure. The first cure meant hunting mosshoof coursers for their glands, and since the Circle holds them sacred, Ogtinc asked it of me with a heavy heart. The poison was ichor of undeath, off the lingering highborne in the Ruins of Eldarath.\n\nThe second cure was the blood of Morphaz, a green drake immune to every poison and disease, deep in the Sunken Temple. Many druids died to learn that. I carried the blood to Greta Mosshoof in Felwood, who could hardly believe it. It will take a lifetime to undo what was done there, but it's a start.",
            quests = {
                { id = 8254, name = "Cenarion Aid", npc = "High Priestess Laurena", faction = "Alliance", mapID = 1453, x = 0.3840, y = 0.2620, location = "High Priestess Laurena, Stormwind" },
                { id = 8254, name = "Cenarion Aid", npc = "Aelthalyste", faction = "Horde", mapID = 1458, x = 0.4820, y = 0.1920, location = "Aelthalyste, Undercity" },
                { id = 8255, name = "Of Coursers We Know", npc = "Ogtinc", mapID = 1447, x = 0.4240, y = 0.4260, location = "Ogtinc, Azshara" },
                { id = 8256, name = "The Ichor of Undeath", npc = "Ogtinc", mapID = 1447, x = 0.4240, y = 0.4260, location = "Ogtinc, Azshara" },
                { id = 8257, name = "Blood of Morphaz", npc = "Ogtinc", instance = "dungeon", mapID = 1447, x = 0.4240, y = 0.4260, location = "Ogtinc, Azshara" },
            },
        },
        {
            chapter = "The Balance of Light and Shadow",
            -- Hidden on WoW Forever: its server refused The Balance of Light
            -- and Shadow in the 1.60.1.70938 and 71037 scans.
            gameVersions = { classicEra = true, tbc = true, forever = false },
            requiredLevel = 60,
            summary = "If you ever bring the Eye of Divinity out of Molten Core, carry it to the Eastern Plaguelands. Eris Havenfire waits there for a priest who has it, with a trial that asks for more than bright prayers.",
            recap = "The Eye of Divinity came out of Molten Core and into my hands, and it led me to Eris Havenfire in the Eastern Plaguelands. Eris had a test in mind.\n\nPeasants. A whole stream of them, running for their lives with the Scourge behind them. My task was to get fifty through alive. If fifteen fell first, I'd failed. A post nearby keeps count of the dead, and you learn quickly not to look at it.\n\nYou learn other things, too. That frightened people run straight into trouble. That you can't heal everyone at once, so you choose, and keep choosing. That shadow is very good at clearing a path, and the Light is for whoever's on it.\n\nFifty made it. Eris gave me what I'd earned, and with the Eye it became Benediction. I never learned a single one of their names. I remember a good many faces.",
            quests = {
                { id = 7621, name = "A Warning", npc = "Eris Havenfire", mapID = 1423, x = 0.2080, y = 0.1840, location = "Eris Havenfire, Eastern Plaguelands" },
                { id = 7622, name = "The Balance of Light and Shadow", npc = "Eris Havenfire", mapID = 23, x = 0.2034, y = 0.1829, location = "Eris Havenfire, Eastern Plaguelands" },
            },
        },
    },
}
