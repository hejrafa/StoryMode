local addonName, SM = ...

-- =============================================================================
-- Classic rogue quests
-- Curated identity chains: iconic abilities, tools, weapons, and mounts.
-- =============================================================================

SM.ClassicRogueQuestData = {
    id = "poisons",  -- from its first title, "Poisons": saved progress and share links use it
    title = "Honor Among Thieves",
    description = "Master Mathias Shaw and Shenthul do not teach by lecture. They send rogues into guarded places, locked boxes, and situations where an antidote matters as much as a blade.\n\nBegin with your faction's poison work, then follow the hints that lead beyond city trainers into a wider trade of signals and reputation.",
    descriptionAlliance = "Master Mathias Shaw does not teach by lecture. SI:7 sends its rogues into guarded places, locked boxes, and situations where an antidote matters as much as a blade.\n\nBegin with the work Shaw hands you, then follow the hints that lead beyond city trainers into a wider trade of signals and reputation.",
    descriptionHorde = "Shenthul does not teach by lecture. The Shattered Hand sends its rogues into guarded places, locked boxes, and situations where an antidote matters as much as a blade.\n\nBegin with the work Shenthul hands you, then follow the hints that lead beyond city trainers into a wider trade of signals and reputation.",
    zone = "Westfall / The Barrens / Hillsbrad Foothills / Ravenholdt",
    zoneByFaction = {
        Alliance = "Stormwind / Westfall / Ravenholdt",
        Horde = "Orgrimmar / The Barrens / Hillsbrad Foothills / Ravenholdt",
    },
    -- Each race's first jobs are in its own starting zone; races without
    -- them start with SI:7 in Stormwind or the Shattered Hand in Orgrimmar.
    zoneByRace = {
        Human = "Elwynn Forest / Westfall / Ravenholdt",
        Dwarf = "Dun Morogh / Westfall / Ravenholdt",
        Gnome = "Dun Morogh / Westfall / Ravenholdt",
        NightElf = "Teldrassil / Westfall / Ravenholdt",
        Orc = "Durotar / The Barrens / Hillsbrad Foothills / Ravenholdt",
        Troll = "Durotar / The Barrens / Hillsbrad Foothills / Ravenholdt",
        Scourge = "Tirisfal Glades / The Barrens / Hillsbrad Foothills / Ravenholdt",
    },
    expansion = "Classic",
    class = "ROGUE",
    gameVersions = { classicEra = true, tbc = true },
    color = { 1.00, 0.96, 0.41 },
    icon = 132320,
    adventureCoverTexture = 131833, -- Deadmines: the Defias hideout, where SI:7 first sends its rogues
    adventureCoverIsLoadingScreen = true,
    -- WoW Forever's Ruins of Lordaeron: an iron gate in the hills, like the way into Ravenholdt Manor.
    foreverCover = { texture = 7963782, texCoords = { 0, 1, 0.1592, 0.8408 } },

    startQuest = { id = 2360, name = "Mathias and the Defias", npc = "Master Mathias Shaw", location = "SI:7, Old Town, Stormwind", faction = "Alliance", mapID = 84, x = 0.7578, y = 0.5984, location = "Master Mathias Shaw, Stormwind" },
    startMapID = 84,
    startX = 0.7620,
    startY = 0.6010,

    npcLocations = {
        ["Master Mathias Shaw"] = { mapID = 84, x = 0.7620, y = 0.6010, location = "SI:7, Old Town, Stormwind" },
        ["Shenthul"] = { mapID = 85, x = 0.4300, y = 0.5360, location = "Cleft of Shadow, Orgrimmar" },
        -- WoW Forever: C's chest, and the Ravenholdt rogues who turn his last job against him.
        ["Dead Drop"] = { mapID = 1421, x = 0.4710, y = 0.7110, location = "a cabin outside Pyrewood Village, Silverpine Forest" },
        ["Fahrad"] = { mapID = 1416, x = 0.8450, y = 0.8020, location = "Fahrad, Ravenholdt Manor, Alterac Mountains" },
        ["Zan Shivsproket"] = { mapID = 1416, x = 0.8600, y = 0.8000, location = "Zan Shivsproket, the basement of Ravenholdt Manor" },
    },

    -- Quest givers' creature display IDs, from WoW Forever's creature cache
    -- (build 70938). Givers missing here show the chapter's icon.
    npcDisplayIDs = {
        ["Shenthul"] = 4360,
        ["Serge Hinott"] = 3678,
        ["Gest"] = 1327,
        ["Myrokos Silentform"] = 13150,
        ["Anastasia Miller"] = 144897,
        -- Quest givers' models from the cmangos Classic database.
        ["Master Mathias Shaw"] = 1736,
        ["Agent Kearnen"] = 5783,
        ["Doc Mixilpixil"] = 6446,
        ["Taskmaster Fizzule"] = 5986,
        ["Osborne the Night Man"] = 1507,
        -- Quest givers' models from Wowhead's WoW Forever data.
        ["Fahrad"] = 5528,
        ["Zan Shivsproket"] = 7004,
        ["Ormok"] = 1328,
        ["Lord Jorach Ravenholdt"] = 6572,
        -- As the Classic mage story has him.
        ["Archmage Xylem"] = 7591,
        -- Added givers' models from the cmangos Classic database.
        ["Keryn Sylvius"] = 1297,
        ["Hogral Bakkan"] = 3436,
        ["Hulfdan Blackbeard"] = 3101,
        ["Onin MacHammar"] = 5648,
        ["Jannok Breezesong"] = 1704,
        ["Syurna"] = 2231,
        ["Kaplak"] = 3749,
        ["Therzok"] = 5190,
        ["Marion Call"] = 1603,
        ["Mennet Carkad"] = 5206,
        ["Andron Gant"] = 5346,
        ["Erion Shadewhisper"] = 2252,
        ["Renzik \"The Shiv\""] = 7613,
        ["Lucius"] = 5752,
        ["Zando'zan"] = 4361,
        ["Wrenix the Wretched"] = 7154,
        ["Arantir"] = 5768,
    },

    chapterIcons = {
        ["The Touch of Zanzil"] = 132273,
        ["The Dead Drop"] = "Interface\\Icons\\inv_misc_horn_04",  -- the Horn of Xelthos, C's first job
        ["Ravenholdt"] = 132331,
        ["Fool Me Twice"] = "Interface\\Icons\\inv_jewelry_necklace_26",  -- the Talisman of Kazdor
        ["The Azure Key"] = "Interface\\Icons\\inv_misc_key_08",  -- the Azure Key, Morphaz's
        ["Snatch and Grab"] = "Interface\\Icons\\inv_weapon_shortblade_26",  -- the Blade of Cunning, every race's first rogue reward
        ["Simple Subterfugin'"] = "Interface\\Icons\\inv_weapon_shortblade_26",
        ["Destiny Calls"] = "Interface\\Icons\\inv_weapon_shortblade_26",
        ["The Shattered Hand"] = "Interface\\Icons\\inv_weapon_shortblade_26",
        ["The Deathstalkers"] = "Interface\\Icons\\inv_weapon_shortblade_26",
        ["Pick Lock"] = "Interface\\Icons\\spell_nature_moonkey",  -- Pick Lock
    },

    chapters = {
        {
            -- A human rogue's first job, for SI:7 (level 10).
            chapter = "Snatch and Grab",
            requiredLevel = 10,
            summary = "Your trainer, Keryn Sylvius, has a package for Master Mathias Shaw in the Stormwind barracks. Shaw may have a small task or two for whoever brings it.",
            recap = "Keryn Sylvius looked me over and figured Mathias Shaw would take me for the cheese delivery, which was charming, and I took the package to Shaw anyway.\n\nShaw's operatives had spotted the Defias running contraband through Jerod's Landing, south of Goldshire, and Shaw wanted their shipping schedule out of the dockmaster's pockets, so I got it. Shaw said it was astonishing that Keryn had finally found a recruit with the makings of a proper rogue, handed me a blade, and told me SI:7 would call on me again.",
            quests = {
                { id = 2205, name = "Seek out SI: 7", npc = "Keryn Sylvius", race = "Human", faction = "Alliance", mapID = 1429, x = 0.4380, y = 0.6580, location = "Keryn Sylvius, Elwynn Forest" },
                { id = 2206, name = "Snatch and Grab", npc = "Master Mathias Shaw", race = "Human", faction = "Alliance", mapID = 1453, x = 0.7580, y = 0.5980, location = "Master Mathias Shaw, Stormwind" },
            },
        },
        {
            -- A dwarf or gnome rogue's first job, for the Hidden Circle (level 10).
            chapter = "Simple Subterfugin'",
            requiredLevel = 10,
            summary = "Hogral Bakkan in Kharanos has a cure for a rogue in search of purpose: take the road up to Ironforge and find Hulfdan Blackbeard of the Hidden Circle in the Forlorn Cavern.",
            recap = "Hulfdan Blackbeard runs the Hidden Circle out of the Forlorn Cavern, and the Circle has values. Mostly, it values valuables. The king was strip-mining the Gol'Bolar Quarry, and the Circle felt he ought to share, quietly.\n\nMy part was a report from Onin MacHammar, out by Gnomeregan, on the steam tank that hauls the quarry's haul. Turns out it takes the long way round, past Gnomeregan, for no reason anyone could see. Hulfdan was delighted, gave me a dagger, and said the Circle would call when step three was ready. I never did find out what step three was.",
            quests = {
                { id = 2218, name = "Road to Salvation", npc = "Hogral Bakkan", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 1426, x = 0.4760, y = 0.5240, location = "Hogral Bakkan, Dun Morogh" },
                { id = 2238, name = "Simple Subterfugin'", npc = "Hulfdan Blackbeard", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 1455, x = 0.5140, y = 0.1460, location = "Hulfdan Blackbeard, Ironforge" },
                { id = 2239, name = "Onin's Report", npc = "Onin MacHammar", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 1426, x = 0.2520, y = 0.4440, location = "Onin MacHammar, Dun Morogh" },
            },
        },
        {
            -- A night elf rogue's first job, for Syurna (level 10).
            chapter = "Destiny Calls",
            requiredLevel = 10,
            summary = "Jannok Breezesong in Dolanaar is hopelessly in love with Syurna, and she won't see him. Carry his rose to Darnassus and see what Syurna makes of the messenger.",
            recap = "Jannok Breezesong is lovestruck. Paintings of Syurna all over the house, days without eating, the whole thing, and Syurna won't see him. So I carried his rose to Darnassus. Syurna said she could have opened a shop with Jannok's flowers, then asked if the courier wanted work.\n\nThe work was Sethir the Ancient, a satyr hiding on a branch near the Oracle Glade. Everyone who'd gone at him with force or with talk had met with doom, so I tried quiet. What he carried was grim news: the sickness in Darkshore's forests had reached Teldrassil.",
            quests = {
                { id = 2241, name = "The Apple Falls", npc = "Jannok Breezesong", race = "NightElf", faction = "Alliance", mapID = 1438, x = 0.5620, y = 0.6000, location = "Jannok Breezesong, Teldrassil" },
                { id = 2242, name = "Destiny Calls", npc = "Syurna", race = "NightElf", faction = "Alliance", mapID = 1457, x = 0.3620, y = 0.2140, location = "Syurna, Darnassus" },
            },
        },
        {
            -- An orc or troll rogue's first job, for the Shattered Hand (level 10).
            chapter = "The Shattered Hand",
            requiredLevel = 10,
            summary = "Kaplak in Razor Hill knows your name, and so does the Shattered Hand. Therzok wants to see you in Orgrimmar's Cleft of Shadow about your future with the Hand.",
            recap = "The Shattered Hand thinks the Warchief is too careful and means to make the Horde strong again from the shadows, which is fine by me, as long as it pays. Therzok's test was to kill Tazan, a troll who trades with the pirates near Ratchet, and bring back his satchel.\n\nThe satchel was locked, of course. Tazan's key was with an assistant named Gamon, a drunk, at the tavern, and I helped myself to it quietly. Inside was what Therzok wanted, and just like that I was the newest member of the Shattered Hand.",
            quests = {
                { id = 1859, name = "Therzok", npc = "Kaplak", race = { "Orc", "Troll" }, faction = "Horde", mapID = 1411, x = 0.5200, y = 0.4340, location = "Kaplak, Durotar" },
                { id = 1963, name = "The Shattered Hand", npc = "Therzok", race = { "Orc", "Troll" }, faction = "Horde", mapID = 1454, x = 0.4280, y = 0.5340, location = "Therzok, Orgrimmar" },
                { id = 1858, name = "The Shattered Hand", npc = "Therzok", race = { "Orc", "Troll" }, faction = "Horde", mapID = 1454, x = 0.4280, y = 0.5340, location = "Therzok, Orgrimmar" },
            },
        },
        {
            -- A Forsaken rogue's first job, for the Deathstalkers (level 10).
            chapter = "The Deathstalkers",
            requiredLevel = 10,
            summary = "Mennet Carkad of the Deathstalkers has taken an interest in you, and you wouldn't want to know what happened to the last few who ignored his summons. He waits in the Rogues' Quarter of the Undercity.",
            recap = "Mennet Carkad recruits for the Deathstalkers, Varimathras's elite guard, and the test came with a warning that it could kill me. First, a letter of introduction off a messenger who runs between Silverpine and the Undercity. The method was up to me.\n\nWith the letter, I walked in on Andron Gant as the messenger he'd been expecting. Andron isn't the suspicious type. He handed over a ledger that proved he'd been helping the Syndicate. I delivered it to Varimathras in person and walked out a Deathstalker.",
            quests = {
                { id = 1885, name = "Mennet Carkad", npc = "Marion Call", race = "Scourge", faction = "Horde", mapID = 1420, x = 0.6160, y = 0.5200, location = "Marion Call, Tirisfal Glades" },
                { id = 1886, name = "The Deathstalkers", npc = "Mennet Carkad", race = "Scourge", faction = "Horde", mapID = 1458, x = 0.8240, y = 0.6920, location = "Mennet Carkad, Undercity" },
                { id = 1898, name = "The Deathstalkers", npc = "Mennet Carkad", race = "Scourge", faction = "Horde", mapID = 1458, x = 0.8240, y = 0.6920, location = "Mennet Carkad, Undercity" },
                { id = 1899, name = "The Deathstalkers", npc = "Andron Gant", race = "Scourge", faction = "Horde", mapID = 1458, x = 0.5440, y = 0.7580, location = "Andron Gant, Undercity" },
                { id = 1978, name = "The Deathstalkers", npc = "Mennet Carkad", race = "Scourge", faction = "Horde", mapID = 1458, x = 0.8240, y = 0.6920, location = "Mennet Carkad, Undercity" },
            },
        },
        {
            -- The rogue's lockpicking (level 16): SI:7's Renzik sends Alliance
            -- rogues to Lucius in Lakeshire; the Shattered Hand sends the Horde's
            -- to Wrenix in Ratchet, and the Deathstalkers also train their own.
            -- Each race's breadcrumb is shown.
            chapter = "Pick Lock",
            requiredLevel = 16,
            summaryAlliance = "Word of your work has reached SI:7, and Renzik \"The Shiv\" wants to see you in Old Town, Stormwind. You've got some talent, but there's still a thing or two to learn.",
            summaryHorde = "The Shattered Hand has asked for you by name. Shenthul waits in the Cleft of Shadow in Orgrimmar, and the training ahead is in stealth and thievery.",
            recapAlliance = "Renzik took one look at me and decided sending me into the field would be suicide, so first, school. That meant Lucius, an SI:7 associate who hangs around the Lakeshire docks with the other good-for-nothings and has been training thieves for years.\n\nThe exam was a chest up at Alther's Mill with a token inside. I cracked it open and came back with my Certificate of Thievery. Lucius said if I died now, at least it would be my own stupidity and not inexperience, which was, I think, meant to be reassuring.",
            recapHorde = "Shenthul wasn't impressed with me, and Zando'zan was worse: a troll who sees things, like the Warchief with a dagger in his back, and says a little too much about them. Zando'zan sent me to Ratchet, to a goblin called Wrenix the Wretched. The last five thieves Wrenix sent after the Southsea treasure came back in pieces.\n\nThe treasure was in the hold of the Tide Razor, a pirate ship down the coast, and it was locked. Wrenix's gizmo gave me the tools, and the pirates gave me the practice. I came back in one piece with the treasure, and Wrenix gave me my cut.",
            quests = {
                { id = 2300, name = "SI:7", npc = "Keryn Sylvius", race = "Human", faction = "Alliance", mapID = 1429, x = 0.4380, y = 0.6580, location = "Keryn Sylvius, Elwynn Forest" },
                { id = 2299, name = "To Hulfdan!", npc = "Hogral Bakkan", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 1426, x = 0.4760, y = 0.5240, location = "Hogral Bakkan, Dun Morogh" },
                { id = 2298, name = "Kingly Shakedown", npc = "Hulfdan Blackbeard", race = { "Dwarf", "Gnome" }, faction = "Alliance", mapID = 1455, x = 0.5140, y = 0.1460, location = "Hulfdan Blackbeard, Ironforge" },
                { id = 2259, name = "Erion Shadewhisper", npc = "Jannok Breezesong", race = "NightElf", faction = "Alliance", mapID = 1438, x = 0.5620, y = 0.6000, location = "Jannok Breezesong, Teldrassil" },
                { id = 2260, name = "Erion's Behest", npc = "Erion Shadewhisper", race = "NightElf", faction = "Alliance", mapID = 1457, x = 0.3440, y = 0.2580, location = "Erion Shadewhisper, Darnassus" },
                { id = 2281, name = "Redridge Rendezvous", npc = "Renzik \"The Shiv\"", faction = "Alliance", mapID = 1453, x = 0.7580, y = 0.6020, location = "Renzik \"The Shiv\", Stormwind" },
                { id = 2282, name = "Alther's Mill", npc = "Lucius", faction = "Alliance", mapID = 1433, x = 0.2820, y = 0.5220, location = "Lucius, Redridge Mountains" },
                { id = 2380, name = "To Orgrimmar!", npc = "Kaplak", race = { "Orc", "Troll" }, faction = "Horde", mapID = 1411, x = 0.5200, y = 0.4340, location = "Kaplak, Durotar" },
                { id = 2378, name = "Find the Shattered Hand", npc = "Mennet Carkad", race = "Scourge", faction = "Horde", mapID = 1458, x = 0.8240, y = 0.6920, location = "Mennet Carkad, Undercity" },
                { id = 2379, name = "Zando'zan", npc = "Shenthul", faction = "Horde", mapID = 1454, x = 0.4300, y = 0.5340, location = "Shenthul, Orgrimmar" },
                { id = 2382, name = "Wrenix of Ratchet", npc = "Zando'zan", faction = "Horde", mapID = 1454, x = 0.4280, y = 0.5300, location = "Zando'zan, Orgrimmar" },
                { id = 2381, name = "Plundering the Plunderers", npc = "Wrenix the Wretched", faction = "Horde", mapID = 1413, x = 0.6300, y = 0.3640, location = "Wrenix the Wretched, The Barrens" },
                { id = 1998, name = "Fenwick Thatros", npc = "Mennet Carkad", race = "Scourge", faction = "Horde", mapID = 1458, x = 0.8240, y = 0.6920, location = "Mennet Carkad, Undercity" },
                { id = 1999, name = "Tools of the Trade", npc = "Mennet Carkad", race = "Scourge", faction = "Horde", mapID = 1458, x = 0.8240, y = 0.6920, location = "Mennet Carkad, Undercity" },
            },
        },
        {
            chapter = "The Touch of Zanzil",  -- both factions' poison work turns on Zanzil's mixture
            requiredLevel = 20,
            summaryAlliance = "Master Mathias Shaw at SI:7 has a job for you in Westfall. Find Agent Kearnen out there for a briefing. Kearnen has been watching the Defias, and Shaw wants to see how you handle yourself.",
            summaryHorde = "Shenthul, down in the Cleft of Shadow in Orgrimmar, has Shattered Hand work for a rogue. Before anything else, you learn the salute. The Shattered Hand likes its business quiet and its greetings complicated.",
            recapAlliance = "Shaw doesn't do pep talks. He sends me to Westfall to see his man Kearnen, and Kearnen points me at a Defias tower full of people who'd love to see me dead. Fine. I lift the key, I'm up the stairs, and there's a chest with a lovely lock on it. I open the lovely lock. Whatever was waiting inside opens me right back.\n\nBy the time I'm standing in front of Shaw again I'm a funny color and the floor won't hold still. The Touch of Zanzil, it turns out, and the only cure in Stormwind is a goblin in the barracks cellar called Doc Mixilpixil. First he has me lie down on his floor so he can look at me. Then he calls it the itis and sends me shopping: wildflowers, a vial, a tube, a spool of thread. Still don't know what the thread was for. It worked, though. And I learned something about poison that day. I'd rather be on the handle end.",
            recapHorde = "Shenthul's idea of hello is a salute you have to learn first. Shattered Hand business. So I learned it, and then he sent me out to the Barrens to fire two flares at a Venture Co. tower and do the salute again for his man inside, Taskmaster Fizzule. Very subtle, the Shattered Hand.\n\nFizzule wanted the tower taken apart, quietly. I lifted the foreman's key, put a few of their people down, and Grand Foreman Gallywix didn't get to keep his head. His lockbox was full of Zanzil's mix, and some of it ended up in me. Shenthul knew the one man who could fix that, Serge Hinott, all the way up in Tarren Mill. Long walk. Then I sat on a stool while he brewed the cure, which is the most patient I have ever been.\n\nFizzule got the head. I got the story.",
            quests = {
                { id = 2360, name = "Mathias and the Defias", npc = "Master Mathias Shaw", faction = "Alliance", mapID = 84, x = 0.7578, y = 0.5984, location = "Master Mathias Shaw, Stormwind" },
                { id = 2359, name = "Klaven's Tower", npc = "Agent Kearnen", faction = "Alliance", mapID = 52, x = 0.6849, y = 0.7008, location = "Agent Kearnen, Westfall" },
                { id = 2607, name = "The Touch of Zanzil", npc = "Master Mathias Shaw", faction = "Alliance", mapID = 84, x = 0.7578, y = 0.5984, location = "Master Mathias Shaw, Stormwind" },
                { id = 2608, name = "The Touch of Zanzil", npc = "Doc Mixilpixil", faction = "Alliance", mapID = 84, x = 0.7804, y = 0.5876, location = "Doc Mixilpixil, Stormwind" },
                { id = 2609, name = "The Touch of Zanzil", npc = "Doc Mixilpixil", faction = "Alliance", mapID = 84, x = 0.7804, y = 0.5876, location = "Doc Mixilpixil, Stormwind" },
                { id = 2460, name = "The Shattered Salute", npc = "Shenthul", faction = "Horde", mapID = 85, x = 0.4305, y = 0.5374, location = "Shenthul, Orgrimmar" },
                { id = 2458, name = "Deep Cover", npc = "Shenthul", faction = "Horde", mapID = 85, x = 0.4305, y = 0.5374, location = "Shenthul, Orgrimmar" },
                { id = 2478, name = "Mission: Possible But Not Probable", npc = "Taskmaster Fizzule", faction = "Horde", mapID = 10, x = 0.5544, y = 0.0556, location = "Taskmaster Fizzule, The Barrens" },
                { id = 2479, name = "Hinott's Assistance", npc = "Shenthul", faction = "Horde", mapID = 85, x = 0.4305, y = 0.5374, location = "Shenthul, Orgrimmar" },
                { id = 2480, name = "Hinott's Assistance", npc = "Serge Hinott", faction = "Horde", mapID = 25, x = 0.6163, y = 0.1919, location = "Serge Hinott, Tarren Mill, Hillsbrad Foothills" },
            },
        },
        {
            -- WoW Forever mails rogues of level 20 a letter signed only "C".
            -- Each job and each payment waits in the same chest; after a job,
            -- the next letter arrives in a city's mailbox.
            chapter = "The Dead Drop",
            requiredLevel = 20,
            gameVersions = { forever = true },
            summary = "A letter turns up in your mailbox. No name. Just a cabin outside Pyrewood Village and one letter at the bottom: C. Somebody wants a rogue who works alone.",
            recap = "Best letter I ever got had no name on it. Just a place, a cabin outside Pyrewood, and one letter at the bottom. C.\n\nIn the cabin there's a chest, and in the chest there's a job: get the Horn of Xelthos out of Shadowfang Keep, and go alone, as if that were a small thing to ask. A goblin called Veenix up in Stonetalon got me past the courtyard gate, and after that it was me, the worgen and a lot of standing very still in corners. I put the horn in the chest and walked off, and a while later another letter tells me my pay is waiting, and good pay at that.\n\nNext job was the Eye of Bhossca, in the Scarlet Monastery. I found a disguise on the grounds and strolled through the place like I'd been converted. Nobody blinked.\n\nNever met C. Never asked. When the money's that good, you don't.",
            quests = {
                { id = 78261, name = "The Horn of Xelthos", npc = "Dead Drop", instance = "dungeon", gameVersions = { forever = true } },
                { id = 78307, name = "The Horn of Xelthos", displayName = "C's Payment", npc = "Dead Drop", gameVersions = { forever = true } },
                { id = 78676, name = "The Eye of Bhossca", npc = "Dead Drop", instance = "dungeon", gameVersions = { forever = true } },
                { id = 78699, name = "The Eye of Bhossca", displayName = "C's Payment", npc = "Dead Drop", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "Ravenholdt",
            requiredLevel = 24,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown).
            legacyChallenges = {
                { 62003, 63987 },  -- Novice Rogue (level 25)
            },
            summary = "Your trainer slips you a seal with a raven on it. Take it to Fahrad at Ravenholdt Manor, hidden in the hills of Hillsbrad. Be ready: your cunning gets tested on the way.",
            recap = "Somebody in the city who knows somebody slips me a seal with a raven on it. Ravenholdt. It's a manor up in the hills above Hillsbrad where the best of us keep house, and you don't just walk up and knock. There's a test of cunning on the way in. I'm writing this, so you can guess how that went.\n\nFahrad met me inside. Lovely old place. Everybody's very polite and nobody turns their back on you. I liked it right away.",
            -- On WoW Forever the manor's work goes on: Myrokos Silentform's war on the Syndicate.
            foreverText = {
                summary = "Your trainer slips you a seal with a raven on it, for Fahrad at Ravenholdt Manor in the hills of Hillsbrad. Mind the test on the way in. Inside, Myrokos Silentform has a quarrel with the Syndicate, and work.",
                recap = "Somebody in the city who knows somebody slips me a seal with a raven on it. Ravenholdt. It's a manor up in the hills above Hillsbrad, and you don't just walk up and knock. There's a test of cunning on the way in. I'm writing this, so you can guess how that went.\n\nOnce you're in, Myrokos Silentform keeps you busy. The Syndicate has been getting cocky up in Alterac, and Myrokos has opinions about that. Lord Tomas, Durnholde Keep: no longer a problem. A scouting report, lifted right out of a Syndicate pocket. The old Perenolde heirlooms, out of the ruins of Alterac before their diggers got there.\n\nBest one was Stromgarde. I put on a stolen Syndicate uniform and walked into the keep like I owned it. Found Anastasia, found the money she'd rather nobody knew about, and suddenly she was very chatty. Then I broke up their little handoff at Thoradin's Wall and carried the prize home.",
            },
            quests = {
                { id = 6681, name = "The Manor, Ravenholdt", npc = "Osborne the Night Man", faction = "Alliance", mapID = 84, x = 0.7400, y = 0.5200, location = "SI:7, Old Town, Stormwind, then Ravenholdt Manor" },
                { id = 6681, name = "The Manor, Ravenholdt", npc = "Gest", faction = "Horde", mapID = 85, x = 0.4300, y = 0.5360, location = "Cleft of Shadow, Orgrimmar, then Ravenholdt Manor" },
                { id = 96779, name = "Syndicate Sabotage", npc = "Myrokos Silentform", mapID = 1416, x = 0.8500, y = 0.8040, location = "Myrokos Silentform, Ravenholdt Manor, Alterac Mountains", gameVersions = { forever = true } },
                { id = 96781, name = "What's the Big Idea?", npc = "Myrokos Silentform", mapID = 1416, x = 0.8500, y = 0.8040, location = "Myrokos Silentform, Ravenholdt Manor, Alterac Mountains", gameVersions = { forever = true } },
                { id = 96782, name = "Covert Extraction", npc = "Myrokos Silentform", mapID = 1416, x = 0.8500, y = 0.8040, location = "Myrokos Silentform, Ravenholdt Manor, Alterac Mountains", gameVersions = { forever = true } },
                { id = 96783, name = "A Way In", npc = "Myrokos Silentform", mapID = 1416, x = 0.8500, y = 0.8040, location = "Myrokos Silentform, Ravenholdt Manor, Alterac Mountains", gameVersions = { forever = true } },
                { id = 96784, name = "Master of Disguise", location = "Stromgarde Keep, Arathi Highlands", gameVersions = { forever = true } },
                { id = 96785, name = "Ain't No Telling", npc = "Anastasia Miller", mapID = 1417, x = 0.2640, y = 0.6320, location = "Anastasia Miller, Stromgarde Keep, Arathi Highlands", gameVersions = { forever = true } },
                { id = 96786, name = "The Syndicate Sting", npc = "Anastasia Miller", mapID = 1417, x = 0.2640, y = 0.6320, location = "Anastasia Miller, Stromgarde Keep, Arathi Highlands", gameVersions = { forever = true } },
                { id = 2358, name = "Horns of Nez'ra", npc = "Arantir", optional = true, mapID = 1433, x = 0.2840, y = 0.5240, location = "Arantir, Redridge Mountains", gameVersions = { classicEra = true, tbc = true, forever = false } },
            },
        },
        {
            -- Once C's jobs are done, a letter from Ravenholdt reaches a city's
            -- mailbox: Fahrad knows who C is.
            chapter = "Fool Me Twice",
            requiredLevel = 45,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown).
            legacyChallenges = {
                { 62004, 63988 },  -- Experienced Rogue (level 45)
                { 62005, 63989 },  -- Master Rogue (level 60)
            },
            gameVersions = { forever = true },
            summary = "A letter from Ravenholdt this time. Fahrad wants a word about the jobs you've been taking. He doesn't say why.",
            recap = "Here's a fun way to find out you've been played. A letter shows up from Ravenholdt. Fahrad. Come home, we need to talk. So I go, and Fahrad sits me down and tells me C has a name. Caius Blackwood. Some big spellcaster in bed with the Syndicate, the very Syndicate I'd been cutting up for Myrokos, and there I was fetching his trinkets for him like a good dog.\n\nSo we fixed it. C wanted one more thing, the Talisman of Kazdor, out of Zul'Farrak. I went in alone, like always, and brought it out, but this time it went to the manor first. Zan Shivsproket took it down to the basement and put a little surprise inside. Anybody tries to pour magic into it or out of it, boom. Then I set it in the chest, same as ever, and walked away whistling.\n\nFahrad says now we wait. Fine by me. Waiting's half the job.",
            quests = {
                { id = 80526, name = "Fool Me Twice", npc = "Fahrad", gameVersions = { forever = true } },
                { id = 80411, name = "The Talisman of Kazdor", npc = "Fahrad", instance = "dungeon", gameVersions = { forever = true } },
                { id = 80453, name = "Best Laid Plans", npc = "Fahrad", gameVersions = { forever = true } },
                { id = 80454, name = "One Last Drop", npc = "Zan Shivsproket", gameVersions = { forever = true } },
                { id = 80455, name = "Biding Our Time", npc = "Dead Drop", gameVersions = { forever = true } },
            },
        },
        {
            -- Any city's rogue trainer passes on Lord Jorach Ravenholdt's
            -- summons (Osborne, Hulfdan Blackbeard and Syurna for the
            -- Alliance, Ormok and Miles Dexter for the Horde); one for each
            -- faction is shown.
            chapter = "The Azure Key",
            requiredLevel = 50,
            summary = "Your trainer has a quiet word for you: Lord Jorach Ravenholdt wants to see you at the manor. The matter is secret, and that's all anyone will say. Lord Ravenholdt doesn't send for just anyone.",
            recap = "When Lord Ravenholdt sends for you, you go. His lordship had lost a little blue bag, and what was in it was a private matter, so I didn't ask. The thieves were already dead. They couldn't get it open either, so they'd sold it to a Timbermaw shaman in Azshara as a holy relic. I got it back, and let's leave it there.\n\nArchmage Xylem had to take the enchantment off the bag, but some savages had torn up the books for that. So I spent a while squashing oozes for the scraps, because oozes pick up everything. Xylem allowed I might not be worthless after all, which from an archmage is high praise.\n\nThat left the key, held by a green drake called Morphaz deep in the Sunken Temple. Morphaz didn't want to part with it. I brought it back anyway, and Lord Ravenholdt let me pick something from the good stores. I still don't know what's in the bag.",
            quests = {
                { id = 8233, name = "A Simple Request", npc = "Osborne the Night Man", faction = "Alliance", mapID = 84, x = 0.7400, y = 0.5200, location = "SI:7, Old Town, Stormwind, then Ravenholdt Manor" },
                { id = 8233, name = "A Simple Request", npc = "Ormok", faction = "Horde", mapID = 85, x = 0.4400, y = 0.5440, location = "Cleft of Shadow, Orgrimmar, then Ravenholdt Manor" },
                { id = 8234, name = "Sealed Azure Bag", npc = "Lord Jorach Ravenholdt", mapID = 1416, x = 0.8600, y = 0.7900, location = "Lord Jorach Ravenholdt, Ravenholdt Manor, Alterac Mountains" },
                { id = 8235, name = "Encoded Fragments", npc = "Archmage Xylem", mapID = 76, x = 0.2971, y = 0.4052, location = "Archmage Xylem, Azshara" },
                { id = 8236, name = "The Azure Key", npc = "Archmage Xylem", instance = "dungeon", mapID = 76, x = 0.2971, y = 0.4052, location = "Archmage Xylem, Azshara" },
            },
        },
    },
}
