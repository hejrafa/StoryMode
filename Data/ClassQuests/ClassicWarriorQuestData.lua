local addonName, SM = ...

-- =============================================================================
-- Classic warrior quests
-- Curated identity chains: iconic abilities, tools, weapons, and mounts.
-- =============================================================================

SM.ClassicWarriorQuestData = {
    id = "whirlwind-weapon",  -- from its earlier title, "Whirlwind Weapon": saved progress and share links use it
    title = "The Warrior's Trials",
    description = "Your warrior trainer has a practical lesson first: learn to stand, endure, and fight with discipline. After that, older tests wait beyond the starting grounds.\n\nSeek the instructors who send warriors to brawls, islands, charms, and a windwatcher's summons. The reward is a weapon, but the road is the real trial.",
    zone = "The Barrens / Stranglethorn Vale / Arathi Highlands",
    zoneByFaction = {
        Alliance = "Stormwind / The Barrens / Stranglethorn Vale / Arathi Highlands",
        Horde = "Orgrimmar / The Barrens / Stranglethorn Vale / Arathi Highlands",
    },
    -- Each race's first trial is near home; races without one start
    -- with their faction's trainers.
    zoneByRace = {
        Human = "Elwynn Forest / The Barrens / Stranglethorn Vale / Arathi Highlands",
        Dwarf = "Dun Morogh / The Barrens / Stranglethorn Vale / Arathi Highlands",
        Gnome = "Dun Morogh / The Barrens / Stranglethorn Vale / Arathi Highlands",
        NightElf = "Teldrassil / The Barrens / Stranglethorn Vale / Arathi Highlands",
        Orc = "Durotar / The Barrens / Stranglethorn Vale / Arathi Highlands",
        Troll = "Durotar / The Barrens / Stranglethorn Vale / Arathi Highlands",
        Tauren = "Mulgore / The Barrens / Stranglethorn Vale / Arathi Highlands",
        Scourge = "Tirisfal Glades / The Barrens / Stranglethorn Vale / Arathi Highlands",
        Skyborne = "Zephras Isle / The Barrens / Stranglethorn Vale / Arathi Highlands",
    },
    expansion = "Classic",
    class = "WARRIOR",
    gameVersions = { classicEra = true, tbc = true },
    color = { 0.78, 0.61, 0.43 },
    icon = 132355,
    adventureCoverTexture = 131824, -- Blackrock Depths: martial arena imagery closest to the warrior weapon trial
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 1638, name = "A Warrior's Training", npc = "Lyria Du Lac", faction = "Alliance", mapID = 37, x = 0.4109, y = 0.6577, location = "Lyria Du Lac, Elwynn Forest" },
    startMapID = 10,
    startX = 0.6800,
    startY = 0.3600,

    chapterIcons = {
        ["Defensive Stance"] = 132341,
        ["Whirlwind Weapon"] = 132408,
        ["Warrior's Armor"] = "Interface\\Icons\\inv_chest_chain_07",  -- the Brutal Hauberk
        ["Voodoo Feathers"] = "Interface\\Icons\\inv_helmet_01",  -- the Fury Visor, one of the hero's rewards
    },

    npcDisplayIDs = {
        -- Quest givers' models from the cmangos Classic database.
        ["Lyria Du Lac"] = 1300,
        ["Harry Burlguard"] = 4996,
        ["Bartleby"] = 5000,
        ["Kyra Windblade"] = 1707,
        ["Elanaria"] = 2197,
        ["Granis Swiftaxe"] = 3431,
        ["Muren Stormpike"] = 4995,
        ["Tormus Deepforge"] = 4950,
        ["Deathguard Dillinger"] = 2855,
        ["Uzzek"] = 4391,
        ["Thun'grim Firegaze"] = 4521,
        ["Wu Shen"] = 3280,
        ["Klannoc Macleod"] = 4955,
        ["Bath'rah the Windwatcher"] = 4954,
        ["Marshal Haggard"] = 1689,
        ["Mathiel"] = 5083,
        ["Coleman Farthing"] = 3516,
        -- Added givers' models from the cmangos Classic database.
        ["Yorus Barleybrew"] = 4944,
        ["Furen Longbeard"] = 4997,
        ["Grimand Elmore"] = 4998,
        ["Klockmort Spannerspan"] = 4999,
        ["Sorek"] = 1375,
        ["Ruga Ragetotem"] = 5373,
        ["Ula'elek"] = 5370,
        ["Orm Stonehoof"] = 5372,
        ["Velora Nitely"] = 5235,
        ["Fallen Hero of the Horde"] = 6775,
        -- Added givers' models from the cmangos Classic database.
        ["Tarshaw Jaggedscar"] = 3743,
    },

    chapters = {
        {
            chapter = "Defensive Stance",
            requiredLevel = 10,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown).
            legacyChallenges = {
                { 61499, 63969 },  -- Novice Warrior (level 25)
            },
            summary = "Your trainer says you swing well enough. Time for your first real trial. Your trainer will tell you who to see, and like most warrior business, it ends with somebody on the ground. Make sure it isn't you.",
            recap = "Warriors learn to hit first. Then they learn to get hit. The second one keeps you alive.\n\nMy first trial was a job, and the job was a fight. It always is. I won, and I brought back what they'd asked for. Nothing clever. Hit the thing, carry the thing, come home.\n\nThen the lesson. Feet set. Shield up. Weight low. Let the blow land where you can take it. You hit softer standing like that. Doesn't matter. The other side tires first.\n\nI hated it at first. Standing still feels like losing. Then I took a few hits in that stance that would have dropped me flat a week before, and I was still up. I came round fast after that.\n\nPeople think a warrior is all swing. The good ones are mostly stand.",
            quests = {
                { id = 94003, name = "The Skybreaker Bulwark", race = "Skyborne", location = "Zephras Isle", gameVersions = { forever = true } },
                { id = 1638, name = "A Warrior's Training", npc = "Lyria Du Lac", race = "Human", faction = "Alliance", mapID = 37, x = 0.4109, y = 0.6577, location = "Lyria Du Lac, Elwynn Forest" },
                { id = 1639, name = "Bartleby the Drunk", npc = "Harry Burlguard", race = "Human", faction = "Alliance", mapID = 84, x = 0.7426, y = 0.3725, location = "Harry Burlguard, Stormwind" },
                { id = 1640, name = "Beat Bartleby", npc = "Bartleby", race = "Human", faction = "Alliance", mapID = 84, x = 0.7378, y = 0.3633, location = "Bartleby, Stormwind" },
                { id = 1665, name = "Bartleby's Mug", npc = "Bartleby", race = "Human", faction = "Alliance", mapID = 84, x = 0.7378, y = 0.3633, location = "Bartleby, Stormwind" },
                { id = 1666, name = "Marshal Haggard", npc = "Harry Burlguard", race = "Human", faction = "Alliance", mapID = 84, x = 0.7426, y = 0.3725, location = "Harry Burlguard, Stormwind" },
                { id = 1667, name = "Dead-tooth Jack", npc = "Marshal Haggard", race = "Human", faction = "Alliance", mapID = 37, x = 0.8461, y = 0.6937, location = "Haggard's home near Eastvale, Elwynn Forest" },
                { id = 1684, name = "Elanaria", npc = "Kyra Windblade", race = "NightElf", faction = "Alliance", mapID = 57, x = 0.5622, y = 0.5920, location = "Kyra Windblade, Teldrassil" },
                { id = 1683, name = "Vorlus Vilehoof", npc = "Elanaria", race = "NightElf", faction = "Alliance", mapID = 89, x = 0.5730, y = 0.3460, location = "Elanaria, Darnassus" },
                { id = 1686, name = "The Shade of Elura", npc = "Elanaria", race = "NightElf", faction = "Alliance", mapID = 89, x = 0.5730, y = 0.3460, location = "Elanaria, Darnassus" },
                { id = 1692, name = "Smith Mathiel", npc = "Elanaria", race = "NightElf", faction = "Alliance", mapID = 89, x = 0.5730, y = 0.3460, location = "Elanaria, Darnassus" },
                { id = 1693, name = "Weapons of Elunite", npc = "Mathiel", race = "NightElf", faction = "Alliance", mapID = 89, x = 0.5951, y = 0.4538, location = "Mathiel, Darnassus" },
                { id = 1679, name = "Muren Stormpike", npc = "Granis Swiftaxe", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 27, x = 0.4736, y = 0.5265, location = "Granis Swiftaxe, Dun Morogh" },
                { id = 1678, name = "Vejrek", npc = "Muren Stormpike", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 87, x = 0.7077, y = 0.9027, location = "Muren Stormpike, Ironforge" },
                { id = 1680, name = "Tormus Deepforge", npc = "Muren Stormpike", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 87, x = 0.7077, y = 0.9027, location = "Muren Stormpike, Ironforge" },
                { id = 1681, name = "Ironband's Compound", npc = "Tormus Deepforge", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 87, x = 0.4840, y = 0.4300, location = "Tormus Deepforge, Ironforge" },
                { id = 1682, name = "Grey Iron Weapons", npc = "Tormus Deepforge", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 87, x = 0.4840, y = 0.4300, location = "Tormus Deepforge, Ironforge" },
                { id = 1818, name = "Speak with Dillinger", npc = "Austil de Mon", race = "Scourge", faction = "Horde", mapID = 18, x = 0.6185, y = 0.5254, location = "Austil de Mon, Tirisfal Glades" },
                { id = 1819, name = "Ulag the Cleaver", npc = "Deathguard Dillinger", race = "Scourge", faction = "Horde", mapID = 18, x = 0.5820, y = 0.5145, location = "Deathguard Dillinger, Tirisfal Glades" },
                { id = 1820, name = "Speak with Coleman", npc = "Deathguard Dillinger", race = "Scourge", faction = "Horde", mapID = 18, x = 0.5820, y = 0.5145, location = "Deathguard Dillinger, Tirisfal Glades" },
                { id = 1821, name = "Agamand Heirlooms", npc = "Coleman Farthing", race = "Scourge", faction = "Horde", mapID = 18, x = 0.6172, y = 0.5229, location = "Gallows' End Tavern, Brill" },
                { id = 1822, name = "Heirloom Weapon", npc = "Coleman Farthing", race = "Scourge", faction = "Horde", mapID = 18, x = 0.6172, y = 0.5229, location = "Gallows' End Tavern, Brill" },
                { id = 1505, name = "Veteran Uzzek", npc = "Tarshaw Jaggedscar", race = { "Orc", "Troll" }, faction = "Horde", mapID = 1411, x = 0.5400, y = 0.4260, location = "Tarshaw Jaggedscar, Durotar" },
                { id = 1505, name = "Veteran Uzzek", npc = "Krang Stonehoof", race = "Tauren", faction = "Horde", mapID = 7, x = 0.4952, y = 0.6059, location = "Krang Stonehoof, Mulgore" },
                { id = 1498, name = "Path of Defense", npc = "Uzzek", race = { "Orc", "Troll", "Tauren" }, faction = "Horde", mapID = 10, x = 0.6138, y = 0.2112, location = "Uzzek, The Barrens" },
                { id = 1502, name = "Thun'grim Firegaze", npc = "Uzzek", race = { "Orc", "Troll", "Tauren" }, faction = "Horde", mapID = 10, x = 0.6138, y = 0.2112, location = "Uzzek, The Barrens" },
                { id = 1503, name = "Forged Steel", npc = "Thun'grim Firegaze", race = { "Orc", "Troll", "Tauren" }, faction = "Horde", mapID = 10, x = 0.5720, y = 0.3020, location = "Thun'grim Firegaze, The Barrens" },
            },
        },
        {
            -- A suit of armor earned by trial, from smith to smith: Yorus Barleybrew's
            -- gauntlet and Furen Longbeard's mail for the Alliance (then a second piece
            -- from a smith of the warrior's own race), Ruga Ragetotem's trial and
            -- Thun'grim Firegaze's Brutal Armor for the Horde.
            chapter = "Warrior's Armor",
            requiredLevel = 20,
            summaryAlliance = "Your trainer passes on a challenge: Yorus Barleybrew, at the inn in Lakeshire, promises a grand reward to any warrior of the Alliance who can pass his trial.",
            summaryHorde = "Ruga Ragetotem has a trial for warriors of growing renown. Your trainer sends you to Camp Taurajo in the Barrens to answer it.",
            recapAlliance = "Yorus Barleybrew runs his trial out of the inn at Lakeshire. First you drink a mug of his family's Barleybrew Scalder. Then you run into the Rethban Caverns, through more gnolls than I'd like, to the first fork and back inside the hour, without dying. I passed, mostly on rage.\n\nThe prize was a shield, and it was in Stormwind, with a shieldsmith named Furen Longbeard who owed Yorus a favor. Furen liked what I'd done, so he offered me mail too, if I fetched the materials. They were hard to find, and Furen admitted he'd figured the chimaeras would eat me, but it was worth it.\n\nFuren learned something making that mail and sent his notes to another smith, and I carried them. That smith wanted to try the trick on a piece of their own, so I fetched for that one too and walked off with a second piece.",
            recapHorde = "Ruga Ragetotem's trial was a race. Down to the Field of Giants, kill the new bugs crawling around there, and bring back their antennae while they're still twitching. They were still twitching when I got back, so I passed.\n\nThen an orc smith named Thun'grim Firegaze sent for me. Wanted to make me a suit of armor, and handed me a list of what it needed, written with near-blind eyes: smoky iron, azurite, iron bars, phlogiston. Thun'grim made the first piece and sent me round the Horde's best smiths for the rest.\n\nA troll in Sen'jin wanted satyr hooves. A tauren in Thunder Bluff sent me to kill a chimaera matriarch for her horn. An armorsmith in the Undercity wanted Dragonmaw shinbones, the sturdy kind, and told me jokes the whole time. None of them landed, and she knew it.",
            quests = {
                { id = 1698, name = "Yorus Barleybrew", npc = "Wu Shen", faction = "Alliance", mapID = 1453, x = 0.7880, y = 0.4540, location = "Wu Shen, Stormwind" },
                { id = 1699, name = "The Rethban Gauntlet", npc = "Yorus Barleybrew", faction = "Alliance", mapID = 1433, x = 0.2660, y = 0.4440, location = "Yorus Barleybrew, Redridge Mountains" },
                { id = 1702, name = "The Shieldsmith", npc = "Yorus Barleybrew", faction = "Alliance", mapID = 1433, x = 0.2660, y = 0.4440, location = "Yorus Barleybrew, Redridge Mountains" },
                { id = 1701, name = "Fire Hardened Mail", npc = "Furen Longbeard", faction = "Alliance", mapID = 1453, x = 0.5740, y = 0.1660, location = "Furen Longbeard, Stormwind" },
                { id = 1782, name = "Furen's Armor", npc = "Furen Longbeard", faction = "Alliance", mapID = 1453, x = 0.5740, y = 0.1660, location = "Furen Longbeard, Stormwind" },
                { id = 1700, name = "Grimand Elmore", npc = "Furen Longbeard", race = "Human", faction = "Alliance", mapID = 1453, x = 0.5740, y = 0.1660, location = "Furen Longbeard, Stormwind" },
                { id = 1705, name = "Burning Blood", npc = "Grimand Elmore", race = "Human", faction = "Alliance", mapID = 1453, x = 0.5160, y = 0.1220, location = "Grimand Elmore, Stormwind" },
                { id = 1706, name = "Grimand's Armor", npc = "Grimand Elmore", race = "Human", faction = "Alliance", mapID = 1453, x = 0.5160, y = 0.1220, location = "Grimand Elmore, Stormwind" },
                { id = 1704, name = "Klockmort Spannerspan", npc = "Furen Longbeard", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 1453, x = 0.5740, y = 0.1660, location = "Furen Longbeard, Stormwind" },
                { id = 1708, name = "Iron Coral", npc = "Klockmort Spannerspan", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 1455, x = 0.6800, y = 0.4680, location = "Klockmort Spannerspan, Ironforge" },
                { id = 1709, name = "Klockmort's Creation", npc = "Klockmort Spannerspan", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 1455, x = 0.6800, y = 0.4680, location = "Klockmort Spannerspan, Ironforge" },
                { id = 1703, name = "Mathiel", npc = "Furen Longbeard", race = "NightElf", faction = "Alliance", mapID = 1453, x = 0.5740, y = 0.1660, location = "Furen Longbeard, Stormwind" },
                { id = 1710, name = "Sunscorched Shells", npc = "Mathiel", race = "NightElf", faction = "Alliance", mapID = 1457, x = 0.5920, y = 0.4540, location = "Mathiel, Darnassus" },
                { id = 1711, name = "Mathiel's Armor", npc = "Mathiel", race = "NightElf", faction = "Alliance", mapID = 1457, x = 0.5920, y = 0.4540, location = "Mathiel, Darnassus" },
                { id = 1823, name = "Speak with Ruga", npc = "Sorek", faction = "Horde", mapID = 1454, x = 0.7980, y = 0.3260, location = "Sorek, Orgrimmar" },
                { id = 1824, name = "Trial at the Field of Giants", npc = "Ruga Ragetotem", faction = "Horde", mapID = 1413, x = 0.4460, y = 0.5940, location = "Ruga Ragetotem, The Barrens" },
                { id = 1825, name = "Speak with Thun'grim", npc = "Ruga Ragetotem", faction = "Horde", mapID = 1413, x = 0.4460, y = 0.5940, location = "Ruga Ragetotem, The Barrens" },
                { id = 1838, name = "Brutal Armor", npc = "Thun'grim Firegaze", faction = "Horde", mapID = 1413, x = 0.5720, y = 0.3020, location = "Thun'grim Firegaze, The Barrens" },
                { id = 1848, name = "Brutal Hauberk", npc = "Thun'grim Firegaze", faction = "Horde", mapID = 1413, x = 0.5720, y = 0.3020, location = "Thun'grim Firegaze, The Barrens" },
                { id = 1839, name = "Ula'elek and the Brutal Gauntlets", npc = "Thun'grim Firegaze", faction = "Horde", mapID = 1413, x = 0.5720, y = 0.3020, location = "Thun'grim Firegaze, The Barrens" },
                { id = 1842, name = "Satyr Hooves", npc = "Ula'elek", faction = "Horde", mapID = 1411, x = 0.5620, y = 0.7440, location = "Ula'elek, Durotar" },
                { id = 1843, name = "Brutal Gauntlets", npc = "Ula'elek", faction = "Horde", mapID = 1411, x = 0.5620, y = 0.7440, location = "Ula'elek, Durotar" },
                { id = 1840, name = "Orm Stonehoof and the Brutal Helm", npc = "Thun'grim Firegaze", faction = "Horde", mapID = 1413, x = 0.5720, y = 0.3020, location = "Thun'grim Firegaze, The Barrens" },
                { id = 1844, name = "Chimaeric Horn", npc = "Orm Stonehoof", faction = "Horde", mapID = 1456, x = 0.3880, y = 0.5660, location = "Orm Stonehoof, Thunder Bluff" },
                { id = 1845, name = "Brutal Helm", npc = "Orm Stonehoof", faction = "Horde", mapID = 1456, x = 0.3880, y = 0.5660, location = "Orm Stonehoof, Thunder Bluff" },
                { id = 1841, name = "Velora Nitely and the Brutal Legguards", npc = "Thun'grim Firegaze", faction = "Horde", mapID = 1413, x = 0.5720, y = 0.3020, location = "Thun'grim Firegaze, The Barrens" },
                { id = 1846, name = "Dragonmaw Shinbones", npc = "Velora Nitely", faction = "Horde", mapID = 1458, x = 0.6240, y = 0.3920, location = "Velora Nitely, Undercity" },
                { id = 1847, name = "Brutal Legguards", npc = "Velora Nitely", faction = "Horde", mapID = 1458, x = 0.6240, y = 0.3920, location = "Velora Nitely, Undercity" },
            },
        },
        {
            chapter = "Whirlwind Weapon",
            requiredLevel = 30,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown).
            legacyChallenges = {
                { 61500, 63970 },  -- Experienced Warrior (level 45)
                { 61501, 63971 },  -- Master Warrior (level 60)
            },
            summary = "Your trainer sends you to Klannoc Macleod, the Islander, who runs a fighting pit on Fray Island in the Barrens. Warriors go there to find out what they're made of. Bring a good weapon and a thick skull.",
            recap = "Here's how I got this.\n\nThe Islander runs a fighting pit on Fray Island, out in the Barrens. You step on the grate and they come at you, one after another, and then Big Will comes. Big Will is well named. I put Big Will on the ground.\n\nThat got me sent to Bath'rah the Windwatcher, up in the Alterac hills. Bath'rah wanted charms and tusks and roots, a cauldron's worth, all to call up an air elemental named Cyclonian.\n\nCyclonian came. Cyclonian is a storm with a temper. I hit it until it stopped being a storm, and I took its heart.\n\nBath'rah set the heart into the weapon I chose. Now it spins. So does anybody standing too close.",
            quests = {
                { id = 1718, name = "The Islander", npc = "Wu Shen", faction = "Alliance", mapID = 84, x = 0.7868, y = 0.4579, location = "Wu Shen, Stormwind, then Fray Island, The Barrens" },
                { id = 1718, name = "The Islander", npc = "Sorek", faction = "Horde", mapID = 85, x = 0.8039, y = 0.3238, location = "Sorek, Orgrimmar, then Fray Island, The Barrens" },
                { id = 1719, name = "The Affray", npc = "Klannoc Macleod", mapID = 10, x = 0.6861, y = 0.4916, location = "Klannoc Macleod, The Barrens" },
                { id = 1791, name = "The Windwatcher", npc = "Klannoc Macleod", mapID = 10, x = 0.6861, y = 0.4916, location = "Klannoc Macleod, The Barrens" },
                { id = 1712, name = "Cyclonian", npc = "Bath'rah the Windwatcher", mapID = 1416, x = 0.8050, y = 0.6692, location = "Bath'rah the Windwatcher, Ravenholdt Manor, Hillsbrad Foothills" },
                { id = 1714, name = "Essence of the Exile", repeatable = true, neededFor = 1712, npc = "Bath'rah's Cauldron", mapID = 1416, x = 0.7932, y = 0.6680, location = "Bath'rah's Cauldron, Alterac Mountains" },
                { id = 1713, name = "The Summoning", npc = "Bath'rah the Windwatcher", mapID = 1416, x = 0.8050, y = 0.6692, location = "Bath'rah the Windwatcher, Ravenholdt Manor, Hillsbrad Foothills" },
                { id = 1792, name = "Whirlwind Weapon", npc = "Bath'rah the Windwatcher", mapID = 1416, x = 0.8050, y = 0.6692, location = "Bath'rah the Windwatcher, Ravenholdt Manor, Hillsbrad Foothills" },
            },
        },
        {
            -- The warrior's Sunken Temple quest: a dead hero of the Horde at the edge
            -- of the Blasted Lands, given by any city's warrior trainer (Wu Shen and
            -- Sorek shown).
            chapter = "Voodoo Feathers",
            requiredLevel = 50,
            summary = "Your trainer has heard of a troubled spirit at the entrance to the Blasted Lands, once a great hero of the Horde. A warrior's honor outlives the body, and it would serve you well to speak with this one.",
            recap = "There's a ghost at the edge of the Blasted Lands, once a hero of the Horde, and it hurts. The ghost wished I could just strike it down and be done, but it's not that simple.\n\nFirst it had to see if I could hit hard. Rexxar used to test his blades on helboars, so I killed seven of them. Then the Shadowsworn, whose rituals hurt it even dead. I hurt them back, plenty.\n\nThe last job took me down into the Sunken Temple after six troll guardians and their magic feathers. The feathers gave the ghost a body again for a moment, long enough to hand me the weapons and armor it wore in life. Said it could feel cold steel again. I'd call that a fair trade.",
            quests = {
                { id = 8417, name = "A Troubled Spirit", npc = "Wu Shen", faction = "Alliance", mapID = 1453, x = 0.7880, y = 0.4540, location = "Wu Shen, Stormwind" },
                { id = 8417, name = "A Troubled Spirit", npc = "Sorek", faction = "Horde", mapID = 1454, x = 0.7980, y = 0.3260, location = "Sorek, Orgrimmar" },
                { id = 8423, name = "Warrior Kinship", npc = "Fallen Hero of the Horde", mapID = 1435, x = 0.3420, y = 0.6600, location = "Fallen Hero of the Horde, Swamp of Sorrows" },
                { id = 8424, name = "War on the Shadowsworn", npc = "Fallen Hero of the Horde", mapID = 1435, x = 0.3420, y = 0.6600, location = "Fallen Hero of the Horde, Swamp of Sorrows" },
                { id = 8425, name = "Voodoo Feathers", npc = "Fallen Hero of the Horde", instance = "dungeon", mapID = 1435, x = 0.3420, y = 0.6600, location = "Fallen Hero of the Horde, Swamp of Sorrows" },
            },
        },
    },
}
