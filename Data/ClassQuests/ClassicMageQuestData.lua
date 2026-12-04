local addonName, SM = ...

-- =============================================================================
-- Classic mage quests
-- Curated identity chains: iconic abilities, tools, weapons, and mounts.
-- =============================================================================

SM.ClassicMageQuestData = {
    id = "mage-s-wand",  -- from its earlier title, "Mage's Wand": saved progress and share links use it
    title = "Tabetha's Lessons",
    description = "A mage's first errands depend on who taught you: a flask of lake water, a lost gadget, a plague-touched garden or a warlock's fetishes. Then come robes, a place in the mages' secret war, and Tabetha in Dustwallow Marsh, where practical magic begins with travel and materials that will not gather themselves.\n\nFollow the lessons that turn study into tools: a wand, an orb of real power, Archmage Xylem's finest work, a strange polymorph, and food enough for hungry companions.",
    zone = "Stormwind / Undercity / Dustwallow Marsh / Azshara / Dire Maul",
    zoneByFaction = {
        Alliance = "Stormwind / Dustwallow Marsh / Azshara / Dire Maul",
        Horde = "Orgrimmar / Undercity / Dustwallow Marsh / Azshara / Dire Maul",
    },
    -- Each race's first errand is near home; races without one start
    -- with Journey to the Marsh in a capital.
    zoneByRace = {
        Human = "Elwynn Forest / Dustwallow Marsh / Azshara / Dire Maul",
        Gnome = "Dun Morogh / Dustwallow Marsh / Azshara / Dire Maul",
        Troll = "Durotar / Dustwallow Marsh / Azshara / Dire Maul",
        Scourge = "Tirisfal Glades / Dustwallow Marsh / Azshara / Dire Maul",
        Skyborne = "Zephras Isle / Dustwallow Marsh / Azshara / Dire Maul",
    },
    expansion = "Classic",
    class = "MAGE",
    gameVersions = { classicEra = true, tbc = true },
    color = { 0.25, 0.78, 0.92 },
    icon = 135932,
    adventureCoverTexture = 131835, -- Dire Maul: arcane library setting for Arcane Refreshment
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 1947, name = "Journey to the Marsh", npc = "Jennea Cannon", mapID = 84, x = 0.3854, y = 0.7934, location = "Jennea Cannon, Stormwind" },
    startMapID = 70,
    startX = 0.4600,
    startY = 0.5700,

    chapterIcons = {
        ["Boughs in the Wind"] = 135463,
        ["Mage's Wand"] = 135463,
        ["Polymorph: Pig"] = 135997,
        ["Arcane Refreshment"] = 132805,
        ["Mirror Lake"] = "Interface\\Icons\\inv_misc_orb_01",  -- Ley Orb
        ["Mage-tastic Gizmonitor"] = "Interface\\Icons\\inv_misc_orb_01",  -- Arcane Orb
        ["The Balnir Farmstead"] = "Interface\\Icons\\inv_misc_orb_01",  -- Arcane Orb
        ["Ju-Ju Heaps"] = "Interface\\Icons\\inv_misc_orb_01",  -- Ley Orb
        ["The Invisible World"] = "Interface\\Icons\\inv_chest_cloth_36",  -- Manaweave Robe
        ["A Finer Garment"] = "Interface\\Icons\\inv_chest_cloth_20",  -- Nether-lace Robe
        ["Celestial Power"] = "Interface\\Icons\\inv_misc_orb_03",  -- Celestial Orb
        ["Destroy Morphaz"] = "Interface\\Icons\\inv_misc_gem_topaz_01",  -- Arcane Crystal Pendant
    },

    npcDisplayIDs = {
        -- Quest givers' models from the cmangos Classic database.
        ["Jennea Cannon"] = 3292,
        ["Tabetha"] = 5375,
        ["Magus Tirth"] = 5374,
        ["Archmage Xylem"] = 7591,
        ["Lorekeeper Lydros"] = 14407,
        -- Quest givers' models from Wowhead's WoW Forever data.
        ["Belann Windwood"] = 139671,
        -- Added givers' models from the cmangos Classic database.
        ["Zaldimar Wefhellt"] = 1294,
        ["Magis Sparkmantle"] = 10215,
        ["Bink"] = 3108,
        ["Cain Firesong"] = 1600,
        ["Anastasia Hartwell"] = 2657,
        ["Uthel'nay"] = 6060,
        ["Un'Thuwa"] = 10171,
        ["Dink"] = 6072,
        ["Wynne Larson"] = 1483,
        ["Josef Gregorian"] = 2634,
        ["High Sorcerer Andromath"] = 5076,
        ["Deino"] = 4523,
        ["Kil'hala"] = 4094,
        ["Elsharin"] = 3293,
        ["Juli Stormkettle"] = 10214,
        ["Pierce Shackleton"] = 2644,
        ["Enyo"] = 4522,
    },

    chapters = {
        {
            chapter = "Boughs in the Wind",
            requiredLevel = 10,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown). The Skyborne's
            -- chapter: the other mages' is on The Invisible World.
            legacyChallenges = {
                { 61994, 63978 },  -- Novice Mage (level 25)
            },
            gameVersions = { forever = true },
            summary = "Belann Windwood in Valanaar has made staves and wands for the High Order's mages for more than a century, and now it's your turn to visit. Belann keeps one of the order's oldest traditions. It asks for a fallen bough, and Belann is particular.",
            recap = "Every mage needs a focus, and the clever ones have theirs made by the best. In Valanaar, the best is Belann Windwood, who has been shaping staves and wands for the High Order for more than a century.\n\nThe price is one of the order's oldest traditions: a fallen bough from the oldest trees on the isle, the kind the wind has been working on longer than anyone has kept count. A Wind-Infused Bough, to be precise, and I always am.\n\nYou'd think a fallen branch would be easy to find. Fallen branches are everywhere. The right one is not. I found it anyway, because I'm good at this.\n\nOut of it Belann made a focus that answers to me and nobody else. It's a tradition, apparently. I prefer to think of it as overdue recognition.",
            quests = {
                { id = 93791, name = "Speak with Belann", race = "Skyborne", location = "Zephras Isle", gameVersions = { forever = true } },
                { id = 93797, name = "Boughs in the Wind", npc = "Belann Windwood", race = "Skyborne", location = "Belann Windwood, Valanaar, Zephras Isle", gameVersions = { forever = true } },
            },
        },
        {
            -- The human mage's first errand (level 10), from Zaldimar Wefhellt in Goldshire.
            chapter = "Mirror Lake",
            requiredLevel = 10,
            summary = "Zaldimar Wefhellt in Goldshire says the mages have a task vital to the safety of Stormwind and Elwynn Forest. Jennea Cannon, who studies in Stormwind's mage district, has the details.",
            recap = "Zaldimar Wefhellt sent me to Jennea Cannon in Stormwind with talk of a task vital to the safety of the whole kingdom. It turned out to be a flask of water, though I'll admit the reasoning behind it was sound. The great magical struggles of the past tore the currents of magic out of their old channels, and Jennea wanted to know whether any of that had seeped into Mirror Lake, southwest of the city gates, since anyone who drinks from it for long might suffer for it.\n\nI filled her flask at the foot of the waterfall and brought it back for testing. She still won't say what cause I've joined, only that I'll know in time. She let me choose between an orb and a staff for my trouble, and I decided I can be patient, as long as the secret turns out to be worth the wait.",
            quests = {
                { id = 1860, name = "Speak with Jennea", npc = "Zaldimar Wefhellt", race = "Human", faction = "Alliance", mapID = 1429, x = 0.4320, y = 0.6620, location = "Zaldimar Wefhellt, Elwynn Forest" },
                { id = 1861, name = "Mirror Lake", npc = "Jennea Cannon", race = "Human", faction = "Alliance", mapID = 1453, x = 0.3840, y = 0.7940, location = "Jennea Cannon, Stormwind" },
            },
        },
        {
            -- The gnome mage's first errand (level 10), from Magis Sparkmantle in Kharanos.
            chapter = "Mage-tastic Gizmonitor",
            requiredLevel = 10,
            summary = "Magis Sparkmantle in Kharanos has word from Bink, a gnome colleague in Ironforge: she has a task she won't trust to anyone but a mage.",
            recap = "Bink talks about three times faster than anyone can listen, but the point came through. When the gnomes fled Gnomeregan, she left her mage-tastic gizmonitor, a device that collects and stores a mage's knowledge in enormous amounts, in a chest in one of the huts outside the city. The huts are crawling with leper gnomes now, and she missed her gizmonitor terribly.\n\nI went in, found the chest and brought the device back to Ironforge, and she was overjoyed. For my trouble, she gave me one of her very first tools as a mage, a little scratched but well tested. Bink also says bad mages are part of the problem, though she got ahead of herself before explaining which problem. I intend to be one of the good ones, and I suspect I already am.",
            quests = {
                { id = 1879, name = "Speak with Bink", npc = "Magis Sparkmantle", race = "Gnome", faction = "Alliance", mapID = 1426, x = 0.4740, y = 0.5200, location = "Magis Sparkmantle, Dun Morogh" },
                { id = 1880, name = "Mage-tastic Gizmonitor", npc = "Bink", race = "Gnome", faction = "Alliance", mapID = 1455, x = 0.2680, y = 0.0860, location = "Bink, Ironforge" },
            },
        },
        {
            -- The Forsaken mage's first errand (level 10); Cain Firesong in Brill sends them on.
            chapter = "The Balnir Farmstead",
            requiredLevel = 10,
            summary = "Anastasia Hartwell in the Undercity has a first task for you on behalf of the mages of the Forsaken. Cain Firesong in Brill can send you to her.",
            recap = "Anastasia Hartwell admits the plague has a certain charm to it, and I can't say she's wrong. Still, the mages of the Forsaken consider it unruly and mean to curtail it, and first they need to know how far into Tirisfal the Lich King's corruption has spread.\n\nThat meant snapdragons from the garden of the Balnir Farmstead in eastern Tirisfal, which I picked and brought back so the apothecaries could study them. She let me choose an orb or a staff for my trouble. It was a small errand, but the Forsaken measure everything, and I would rather be the one holding the measuring stick.",
            quests = {
                { id = 1881, name = "Speak with Anastasia", npc = "Cain Firesong", race = "Scourge", faction = "Horde", optional = true, mapID = 1420, x = 0.6180, y = 0.5240, location = "Cain Firesong, Tirisfal Glades" },
                { id = 1882, name = "The Balnir Farmstead", npc = "Anastasia Hartwell", race = "Scourge", faction = "Horde", mapID = 1458, x = 0.8440, y = 0.1100, location = "Anastasia Hartwell, Undercity" },
            },
        },
        {
            -- The troll mage's first errand (level 10); Uthel'nay in Orgrimmar sends them on.
            chapter = "Ju-Ju Heaps",
            requiredLevel = 10,
            summary = "Un'Thuwa, the tribal mage of Sen'jin Village, has felt a disturbance in the magic of Durotar and is asking for help. Uthel'nay in Orgrimmar can send you to him.",
            recap = "Un'Thuwa, the tribal mage of Sen'jin Village, felt something wrong in the flow of Durotar's magic, and it didn't take long to name the cause. Zalazane, the warlock of the Echo Isles, had placed tainted fetishes called ju-ju heaps among his huts, and they were corrupting the wildlife and feeding the warlocks and infernal things hiding in Durotar's darker corners.\n\nI crossed to the main isle and destroyed four of the heaps, and Un'Thuwa sensed it the moment the last one fell. With time and luck, he says, the magic will flow as it should again. He also says I've shown the mages of the Horde what I'm worth, which I could have told them myself, though it does sound better coming from him.",
            quests = {
                { id = 1883, name = "Speak with Un'thuwa", npc = "Uthel'nay", race = "Troll", faction = "Horde", optional = true, mapID = 1454, x = 0.3880, y = 0.8540, location = "Uthel'nay, Orgrimmar" },
                { id = 1884, name = "Ju-Ju Heaps", npc = "Un'Thuwa", race = "Troll", faction = "Horde", mapID = 1411, x = 0.5620, y = 0.7500, location = "Un'Thuwa, Durotar" },
            },
        },
        {
            -- The first robe (level 15): invisible creatures in a Stormwind tavern or an
            -- Undercity alchemist's shop, then the materials for the robe. The
            -- trainers' summons are optional; Jennea and Anastasia give the rest.
            chapter = "The Invisible World",
            requiredLevel = 15,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown). For the mages
            -- of the older races: the Skyborne's is on Boughs in the Wind.
            legacyChallenges = {
                { 61994, 63978 },  -- Novice Mage (level 25)
            },
            summaryAlliance = "Your teachers think you're ready for your true lessons and a place in the secret war the mages wage. Jennea Cannon in Stormwind has a task that will open your first window into the invisible world.",
            summaryHorde = "The mages of the Undercity have detected a magical disturbance inside the city itself. Anastasia Hartwell wants a mage of the Horde to investigate it.",
            recapAlliance = "Jennea Cannon promised me my first window into the invisible world, and it turned out to be a tavern. Strange invisible creatures were wandering the Blue Recluse in Stormwind, and she feared a mana rift had formed there. I read the cantation of manifestation to make them visible, subdued them and caught three in containment coffers so she could work out how they slipped into our world. My value to the society of mages grows, she said, and I don't disagree.\n\nThen came my first wizard's robe. Wynne Larson of the Larson Clothiers needed linen, which is easy to find, and charged rift gems, which are only found in the dwarven miners' crates in the Silver Stream Mine of Loch Modan, which is less easy. I brought her both, and she wove the gems into a Manaweave Robe. When people ask where I got it, she wants me to mention her shop, though I plan to tell them I earned it.",
            recapHorde = "Invisible creatures made of nothing but magic were wandering Algernon's alchemist shop in the Undercity, and the city's mages wanted to know why. Anastasia Hartwell gave me a scroll to make them visible and a chest of containment coffers. I read the scroll in the shop, subdued the creatures with my spells and caught three for her to study. If a rift let them in, she wants to know whether it opened by chance or because some power opened it on purpose, and I would very much like to know that too.\n\nMy reward was my first mage's robes, and the materials were mine to find: linen, and mana gems from the Dalaran mages of Silverpine. Anastasia admitted their beliefs are close to ours and killing them is somewhat distasteful, but if they can't resist us, she said, they don't deserve their lives. Josef Gregorian, the Undercity's tailor, made them into spellfire robes and told me to wear them well, which comes naturally to me.",
            quests = {
                { id = 1919, name = "Report to Jennea", npc = "Zaldimar Wefhellt", race = "Human", faction = "Alliance", optional = true, mapID = 1429, x = 0.4320, y = 0.6620, location = "Zaldimar Wefhellt, Elwynn Forest" },
                { id = 1919, name = "Report to Jennea", npc = "Dink", race = "Gnome", faction = "Alliance", optional = true, mapID = 1455, x = 0.2680, y = 0.0840, location = "Dink, Ironforge" },
                { id = 1920, name = "Investigate the Blue Recluse", npc = "Jennea Cannon", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 1453, x = 0.3840, y = 0.7940, location = "Jennea Cannon, Stormwind" },
                { id = 1921, name = "Gathering Materials", npc = "Jennea Cannon", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 1453, x = 0.3840, y = 0.7940, location = "Jennea Cannon, Stormwind" },
                { id = 1941, name = "Manaweave Robe", npc = "Wynne Larson", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 1453, x = 0.4160, y = 0.7660, location = "Wynne Larson, Stormwind" },
                { id = 1959, name = "Report to Anastasia", npc = "Uthel'nay", race = "Troll", faction = "Horde", optional = true, mapID = 1454, x = 0.3880, y = 0.8540, location = "Uthel'nay, Orgrimmar" },
                { id = 1960, name = "Investigate the Alchemist Shop", npc = "Anastasia Hartwell", race = { "Scourge", "Troll" }, faction = "Horde", mapID = 1458, x = 0.8440, y = 0.1100, location = "Anastasia Hartwell, Undercity" },
                { id = 1961, name = "Gathering Materials", npc = "Anastasia Hartwell", race = { "Scourge", "Troll" }, faction = "Horde", mapID = 1458, x = 0.8440, y = 0.1100, location = "Anastasia Hartwell, Undercity" },
                { id = 1962, name = "Spellfire Robes", npc = "Josef Gregorian", race = { "Scourge", "Troll" }, faction = "Horde", mapID = 1458, x = 0.7040, y = 0.3040, location = "Josef Gregorian, Undercity" },
            },
        },
        {
            -- The adept's garment (level 26): a fallen mage's book or the waters of
            -- Xavian, then the materials for the robe. The summons are optional.
            chapter = "A Finer Garment",
            requiredLevel = 26,
            summaryAlliance = "High Sorcerer Andromath wants to see you at the top of the mages' tower in Stormwind. He's one of the most powerful mages not locked away in Dalaran, so his council is high council indeed.",
            summaryHorde = "The troll mage Deino needs help with a task vital to the society of mages, and Anastasia Hartwell is sending you to Orgrimmar to find her.",
            recapAlliance = "High Sorcerer Andromath told me about three mages who once studied in his tower, until one of them, Morganth, fell to the dark arts and was banished. Morganth took a powerful book with him to his new domain, the Tower of Ilgalar in Redridge: Ur's Treatise on Shadow Magic. I went into the tower, found the book in his library and brought it back. Andromath had feared Morganth might have opened it, but the seals they placed on it still held.\n\nAfter that he decided I deserved a garment more suited to an adept mage. It needed pristine silk from the carrion recluses of Duskwood, and only the finest would do, and Wynne Larson did the rest. She joked about making it a little short so she could keep some of the silk for herself, and I checked the hem anyway, because I'm thorough.",
            recapHorde = "Deino wanted a sample of the waters of Xavian, the ancient city deep in eastern Ashenvale, taken from the foot of its highest waterfall, where the water is said to hold vast magical power. The satyrs who hold the ruins now don't like mages prying into their affairs. I pried anyway and brought her the flask.\n\nIn return she arranged new robes, as long as I gathered the materials: locks of hair from the laughing sisters, the dryads near the Raynewood Retreat, who would never have parted with it willingly. Kil'hala, the troll tailor at the Crossroads, wove it into nether-lace and asked me to put in a good word with Deino. I'll mention it to her, provided the robe holds up as well as he claims.",
            quests = {
                { id = 1939, name = "High Sorcerer Andromath", npc = "Jennea Cannon", race = { "Human", "Gnome" }, faction = "Alliance", optional = true, mapID = 1453, x = 0.3840, y = 0.7940, location = "Jennea Cannon, Stormwind" },
                { id = 1938, name = "Ur's Treatise on Shadow Magic", npc = "High Sorcerer Andromath", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 1453, x = 0.3760, y = 0.8140, location = "High Sorcerer Andromath, Stormwind" },
                { id = 1940, name = "Pristine Spider Silk", npc = "High Sorcerer Andromath", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 1453, x = 0.3760, y = 0.8140, location = "High Sorcerer Andromath, Stormwind" },
                { id = 1942, name = "Astral Knot Garment", npc = "Wynne Larson", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 1453, x = 0.4160, y = 0.7660, location = "Wynne Larson, Stormwind" },
                { id = 1943, name = "Speak with Deino", npc = "Anastasia Hartwell", race = { "Scourge", "Troll" }, faction = "Horde", optional = true, mapID = 1458, x = 0.8440, y = 0.1100, location = "Anastasia Hartwell, Undercity" },
                { id = 1944, name = "Waters of Xavian", npc = "Deino", race = { "Scourge", "Troll" }, faction = "Horde", mapID = 1454, x = 0.3840, y = 0.8540, location = "Deino, Orgrimmar" },
                { id = 1945, name = "Laughing Sisters", npc = "Deino", race = { "Scourge", "Troll" }, faction = "Horde", mapID = 1454, x = 0.3840, y = 0.8540, location = "Deino, Orgrimmar" },
                { id = 1946, name = "Nether-lace Garment", npc = "Kil'hala", race = { "Scourge", "Troll" }, faction = "Horde", mapID = 1413, x = 0.5220, y = 0.3160, location = "Kil'hala, The Barrens" },
            },
        },
        {
            chapter = "Mage's Wand",
            requiredLevel = 30,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown).
            legacyChallenges = {
                { 61995, 63979 },  -- Experienced Mage (level 45)
            },
            summary = "Your trainer says it's time you met Tabetha. She lives out in Dustwallow Marsh, far from any library, and she's where trainers send a mage once book learning stops being enough.",
            recap = "Tabetha lives out in Dustwallow Marsh, and she's who the trainers send you to when you're ready for a wand. Practical sort. Knows her business.\n\nShe wanted a book called Rituals of Power, which Magus Tirth keeps in a strongbox out on the Shimmering Flats. The box only opens to the right phrase, and nobody was going to just tell me the phrase. I had to go and find it. Frankly, that was the easiest part of the whole affair. Words are what I do.\n\nAfter a little shopping, jade and a bramble with lightning still crackling in it, Tabetha did her ritual. I watched very closely. I walked out with a wand of my own school.\n\nMost people think a wand is a stick that throws sparks. Most people are right. But it's my stick, and the sparks go exactly where I tell them.",
            quests = {
                { id = 1947, name = "Journey to the Marsh", npc = "Jennea Cannon", faction = "Alliance", mapID = 84, x = 0.3854, y = 0.7934, location = "Jennea Cannon, Stormwind" },
                { id = 1947, name = "Journey to the Marsh", npc = "Deino", faction = "Horde", mapID = 85, x = 0.3845, y = 0.8613, location = "Deino, Orgrimmar" },
                { id = 1949, name = "Hidden Secrets", npc = "Tabetha", mapID = 70, x = 0.4606, y = 0.5709, location = "Tabetha, Dustwallow Marsh" },
                { id = 1950, name = "Get the Scoop", npc = "Magus Tirth", mapID = 64, x = 0.7829, y = 0.7570, location = "Magus Tirth, Thousand Needles" },
                { id = 1951, name = "Rituals of Power", npc = "Magus Tirth", mapID = 64, x = 0.7829, y = 0.7570, location = "Magus Tirth, Thousand Needles" },
                { id = 1948, name = "Items of Power", npc = "Tabetha", mapID = 70, x = 0.4606, y = 0.5709, location = "Tabetha, Dustwallow Marsh" },
                { id = 1952, name = "Mage's Wand", npc = "Tabetha", mapID = 70, x = 0.4606, y = 0.5709, location = "Tabetha, Dustwallow Marsh" },
            },
        },
        {
            -- Tabetha's Celestial Orb (level 40). Any city's mage trainer passes on the
            -- call (one per starting city shown).
            chapter = "Celestial Power",
            requiredLevel = 40,
            summary = "Your trainer is sending you back to Tabetha in Dustwallow Marsh, this time to make an orb or a staff of real power. She warns that the process is perilous and could mean someone's death, though she hopes it will be somebody else's.",
            recap = "Tabetha's recipe for a proper orb starts with somebody else's. The Burning Blade summoners at the Mannoroc Coven in Desolace carry fine orbs with demons bound inside, so I took one. Tabetha drew the demon out, and I had to kill it before it could slip back in, which I managed, though she made a point of telling me it might come looking for me later with big, scaly friends.\n\nNext the orb needed a power source, and the best ones are always the oldest and hardest to get. That meant the obsidian sentinel in Uldaman, which several of her colleagues were sure would be the end of me, and we proved them wrong. Last, Tabetha tore open a mana rift, and I cut down twelve mana surges before it closed so she could pour their energy into the orb. She made me a Celestial Orb, or a staff if I preferred, and admitted she had doubted me for a second or two, which is more than I ever did.",
            quests = {
                { id = 1953, name = "Return to the Marsh", npc = "Jennea Cannon", excludeRace = "Gnome", faction = "Alliance", mapID = 1453, x = 0.3840, y = 0.7940, location = "Jennea Cannon, Stormwind" },
                { id = 1953, name = "Return to the Marsh", npc = "Bink", race = "Gnome", faction = "Alliance", mapID = 1455, x = 0.2680, y = 0.0860, location = "Bink, Ironforge" },
                { id = 1953, name = "Return to the Marsh", npc = "Anastasia Hartwell", excludeRace = "Troll", faction = "Horde", mapID = 1458, x = 0.8440, y = 0.1100, location = "Anastasia Hartwell, Undercity" },
                { id = 1953, name = "Return to the Marsh", npc = "Uthel'nay", race = "Troll", faction = "Horde", mapID = 1454, x = 0.3880, y = 0.8540, location = "Uthel'nay, Orgrimmar" },
                { id = 1954, name = "The Infernal Orb", npc = "Tabetha", mapID = 1445, x = 0.4600, y = 0.5700, location = "Tabetha, Dustwallow Marsh" },
                { id = 1955, name = "The Exorcism", npc = "Tabetha", mapID = 1445, x = 0.4600, y = 0.5700, location = "Tabetha, Dustwallow Marsh" },
                { id = 1956, name = "Power in Uldaman", npc = "Tabetha", instance = "dungeon", mapID = 1445, x = 0.4600, y = 0.5700, location = "Tabetha, Dustwallow Marsh" },
                { id = 1957, name = "Mana Surges", npc = "Tabetha", mapID = 1445, x = 0.4600, y = 0.5700, location = "Tabetha, Dustwallow Marsh" },
                { id = 1958, name = "Celestial Power", npc = "Tabetha", mapID = 1445, x = 0.4600, y = 0.5700, location = "Tabetha, Dustwallow Marsh" },
            },
        },
        {
            -- Archmage Xylem's Sunken Temple quest (level 50). Any city's mage trainer
            -- passes on the call (one per starting city shown); Sanath Lim-yo takes
            -- you up to the tower.
            chapter = "Destroy Morphaz",
            requiredLevel = 50,
            summary = "Archmage Xylem has been asking around for a mage of your experience. His tower stands atop the cliffs of Azshara, and the only way up is a teleport from his arrogant servant, Sanath Lim-yo, who camps below it, north of where the road forks at the Ruins of Eldarath.",
            recap = "Archmage Xylem lives atop a cliff in Azshara, and his servant Sanath Lim-yo sneered at me before teleporting me up. Xylem's first errands were the kind a mage can respect. The blood elves along the cliffs grind magical items into a glittering dust, and when Xylem's apprentice went to trade for some, they killed him, so I collected it with the kind of persuasion that comes in volleys of arcane missiles. Then I took enchanted coral back from the Spitelash sirens, who had all but stripped the bay of it.\n\nThe real test lay in the Sunken Temple. Years ago a green drake named Morphaz ambushed Xylem and swallowed another of his apprentices whole, along with an arcane shard of unsurpassed size and quality. We cut the shard out of the drake's stomach, and it had grown over the years on the drake's energy. With it, Xylem's full power to forge the arcane came back, and the first thing he made with it was mine.",
            quests = {
                { id = 8250, name = "Magecraft", npc = "Elsharin", excludeRace = "Gnome", faction = "Alliance", mapID = 1453, x = 0.3700, y = 0.8120, location = "Elsharin, Stormwind" },
                { id = 8250, name = "Magecraft", npc = "Juli Stormkettle", race = "Gnome", faction = "Alliance", mapID = 1455, x = 0.2620, y = 0.0720, location = "Juli Stormkettle, Ironforge" },
                { id = 8250, name = "Magecraft", npc = "Pierce Shackleton", excludeRace = "Troll", faction = "Horde", mapID = 1458, x = 0.8520, y = 0.1460, location = "Pierce Shackleton, Undercity" },
                { id = 8250, name = "Magecraft", npc = "Enyo", race = "Troll", faction = "Horde", mapID = 1454, x = 0.3840, y = 0.8580, location = "Enyo, Orgrimmar" },
                { id = 8251, name = "Magic Dust", npc = "Archmage Xylem", mapID = 1447, x = 0.2920, y = 0.4020, location = "Archmage Xylem, Azshara" },
                { id = 8252, name = "The Siren's Coral", npc = "Archmage Xylem", mapID = 1447, x = 0.2920, y = 0.4020, location = "Archmage Xylem, Azshara" },
                { id = 8253, name = "Destroy Morphaz", npc = "Archmage Xylem", instance = "dungeon", mapID = 1447, x = 0.2920, y = 0.4020, location = "Archmage Xylem, Azshara" },
            },
        },
        {
            chapter = "Polymorph: Pig",
            requiredLevel = 60,
            summary = "Archmage Xylem lives in a tower atop the cliffs of Azshara, about as far from anyone as a tower can get. Xylem wants a Prismatic Shell, and a warlord named Krellian has one. Archmages call this research.",
            recap = "Archmage Xylem keeps a tower on the cliffs of Azshara, and when an archmage that far from anywhere asks for help, it's never boring.\n\nPolymorph does something odd to the Spitelash naga. Turn one into a sheep, and a few seconds later a copy of it falls out of the spell, as though the magic can't decide what it's holding. You kill the copy. Xylem needed fifty.\n\nFifty. I sheeped half the coast. It was the most scientific afternoon of my life.\n\nAnd what do fifty scraps of broken magic teach you? How to turn someone into a pig. Is a pig better than a sheep? It's funnier, and I've come to believe that counts.",
            quests = {
                { id = 9362, name = "Warlord Krellian", npc = "Archmage Xylem", mapID = 76, x = 0.2971, y = 0.4052, location = "Archmage Xylem, Azshara" },
                { id = 90789, name = "Scalebeard", npc = "Archmage Xylem", optional = true, mapID = 76, x = 0.2971, y = 0.4052, location = "Archmage Xylem, Azshara", gameVersions = { forever = true }, recapAfter = 1, recap = "The errand was a Prismatic Shell, and a warlord called Krellian had one. Had. The real work came after." },
                { id = 9364, name = "Fragmented Magic", npc = "Archmage Xylem", mapID = 76, x = 0.2971, y = 0.4052, location = "Archmage Xylem, Azshara" },
            },
        },
        {
            chapter = "Arcane Refreshment",
            requiredLevel = 60,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown).
            legacyChallenges = {
                { 61996, 63980 },  -- Master Mage (level 60)
            },
            summary = "Deep in Dire Maul, Lorekeeper Lydros still keeps the Athenaeum, and still knows a spell or two worth learning. The price is the essence of Hydrospawn, a water elemental loose in the Warpwood Quarter. Lydros calls that a fair trade.",
            recap = "Dire Maul has a library, the Athenaeum, and in it sits Lorekeeper Lydros, who looks after a great many books and a few very good spells. I liked Lydros at once. Anyone who stays in a ruin for the reading has their priorities in order.\n\nThe spell's price was the essence of Hydrospawn, a water elemental loose in the Warpwood Quarter. Hydrospawn didn't care to be anybody's price. It was a damp afternoon. I brought the essence back.\n\nWhat I got for it isn't flashy. No fire, no frost, nothing anyone will write a song about. But a fight is a short thing between two long rests. Anyone can throw a fireball. Not everyone can bring refreshments, and at the end of a long day underground, you'd be amazed which one people remember.",
            quests = {
                { id = 7463, name = "Arcane Refreshment", npc = "Lorekeeper Lydros", mapID = 238, x = 0.7367, y = 0.1713, location = "Lorekeeper Lydros, Athenaeum, Dire Maul" },
            },
        },
    },
}
