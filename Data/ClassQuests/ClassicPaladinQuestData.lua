local addonName, SM = ...

-- =============================================================================
-- Classic paladin quests
-- Curated identity chains: iconic abilities, tools, weapons, and mounts.
-- =============================================================================

SM.ClassicPaladinQuestData = {
    title = "The Tome of Valor",
    description = "Speak with Duthorian Rall and take up the Tome of Valor. A paladin's lessons are not only prayers; they ask for aid given, judgment shown, and materials gathered with care.\n\nFollow the order's tests from early duty to the rites reserved for those who have carried the Light long enough to be trusted with more.",
    descriptionHorde = "Aramis Hammerhand in Tirisfal Glades believes the Light still answers you, whatever anyone else thinks. A paladin's lessons are not only prayers; they ask for aid given, judgment shown, and materials gathered with care.\n\nFollow the order's tests from your first doubts to the rites reserved for those who have carried the Light long enough to be trusted with more.",
    zone = "Stormwind / Ironforge / Western Plaguelands / Scholomance",
    -- WoW Forever adds Forsaken paladins, so the Alliance limit sits on the
    -- Alliance chapters and quest lines rather than on the story.
    zoneByFaction = {
        Alliance = "Stormwind / Ironforge / Western Plaguelands / Scholomance",
        Horde = "Tirisfal Glades / Silverpine Forest / Scholomance",
    },
    -- Humans and dwarves start with the Tome of Divinity near home.
    zoneByRace = {
        Human = "Elwynn Forest / Stormwind / Western Plaguelands / Scholomance",
        Dwarf = "Dun Morogh / Ironforge / Western Plaguelands / Scholomance",
    },
    expansion = "Classic",
    class = "PALADIN",
    gameVersions = { classicEra = true, tbc = true },
    color = { 0.96, 0.55, 0.73 },
    icon = 135920,
    adventureCoverTexture = 131868, -- Scholomance: final charger judgment and redemption trial
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 1793, name = "The Tome of Valor", npc = "Duthorian Rall", faction = "Alliance", mapID = 84, x = 0.3981, y = 0.2980, location = "Duthorian Rall, Stormwind" },
    startMapID = 84,
    startX = 0.3900,
    startY = 0.3200,

    chapterIcons = {
        ["The Tome of Valor"] = 133739,
        ["The Test of Righteousness"] = 132401,
        ["A Paladin's Steed"] = 136103,
        ["The Charger"] = 136103,
        ["The Tome of Divinity"] = "Interface\\Icons\\spell_holy_resurrection",  -- Redemption
        ["The Tome of Nobility"] = "Interface\\Icons\\spell_nature_swiftness",  -- Summon Warhorse
        ["Forging the Mightstone"] = "Interface\\Icons\\inv_stone_15",  -- the Holy Mightstone
    },

    npcDisplayIDs = {
        -- Quest givers' models from the cmangos Classic database.
        ["Duthorian Rall"] = 4885,
        ["Daphne Stilwell"] = 4894,
        ["Jordan Stilwell"] = 4893,
        ["Bailor Stonehand"] = 4911,
        ["Thundris Windweaver"] = 1770,
        ["Nathanos Blightcaller"] = 11814,
        ["Ancient Equine Spirit"] = 14585,
        ["High Priest Rohan"] = 11053,
        ["Lord Grayson Shadowbreaker"] = 1499,
        ["Grimand Elmore"] = 4998,
        ["Merideth Carlson"] = 3689,
        -- Quest givers' models from Wowhead's WoW Forever data.
        ["Aramis Hammerhand"] = 129405,
        ["Breton Samuels"] = 129977,
        ["Danitha Morr"] = 129985,
        ["Tanis Alderwood"] = 140309,
        ["Deathguard Billmuth"] = 7117,
        ["Deathguard Falgan"] = 1666,
        ["Lumina Windsinger"] = 131648,
        -- Added givers' models from the cmangos Classic database.
        ["Brother Wilhelm"] = 1299,
        ["Brandur Ironhammer"] = 3087,
        ["Stephanie Turner"] = 4888,
        ["Gazin Tenorm"] = 4887,
        ["Henze Faulk"] = 4886,
        ["Azar Stronghammer"] = 1622,
        ["Tiza Battleforge"] = 4892,
        ["John Turner"] = 4889,
        ["Muiredon Battleforge"] = 4891,
        ["Narm Faulk"] = 4890,
        ["Arthur the Faithful"] = 3284,
        ["Commander Ashlam Valorfist"] = 10151,
        ["High Priest Thel'danis"] = 11395,
        -- The Divine Storm's givers, from AzerothCore's database.
        ["Delgren the Purifier"] = 2531,
        ["Katherine the Pure"] = 3289,
        ["Ursula Deline"] = 3291,
    },

    chapters = {
        {
            chapter = "Rediscovering the Light",
            requiredLevel = 2,
            faction = "Horde",
            gameVersions = { forever = true },
            summary = "In Deathknell, Aramis Hammerhand teaches what the Light still asks of a paladin, and Aramis isn't one for long lectures. The Deathguard nearby are hurt, the Light heals, and you know the words. Start there.",
            recap = "My training started in Deathknell, under Aramis Hammerhand. What I learned there: the Light doesn't care what you were, only what you do with it. Also, it takes some getting used to.\n\nAramis put me to work on the injured Deathguard. Five of them, five times the Holy Light, five soldiers back on their feet. Not glamorous. It's the job, and I've always liked the job.\n\nThen there was a frightened paladin in Deathknell, a brother of the order who couldn't make his peace with what he'd become. I didn't have a speech ready. I offered what help I could and hoped it was a start. Some wounds the Light reaches slowly.\n\nAfter that, Aramis pointed me down the road to Brill, where Shari Stilwell was waiting to take over my education. I'm good at going where I'm pointed. It's one of my better qualities, and I have several.",
            quests = {
                { id = 90902, name = "Rediscovering the Light", npc = "Aramis Hammerhand", faction = "Horde", race = "Scourge", mapID = 1420, x = 0.3100, y = 0.6620, location = "Aramis Hammerhand, Deathknell, Tirisfal Glades", gameVersions = { forever = true },
                    guidanceQuests = {
                        { id = 364, name = "The Mindless Ones", npc = "Shadow Priest Sarvis", mapID = 1420, x = 0.3080, y = 0.6620 },
                        { id = 98601, name = "A Difficult Path", npc = "Shadow Priest Sarvis", mapID = 1420, x = 0.3080, y = 0.6620 },
                    },
                },
                { id = 91208, name = "Coming to Terms", npc = "Aramis Hammerhand", faction = "Horde", race = "Scourge", mapID = 1420, x = 0.3100, y = 0.6620, location = "Aramis Hammerhand, Deathknell, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 91209, name = "Continue Your Training", npc = "Aramis Hammerhand", faction = "Horde", race = "Scourge", mapID = 1420, x = 0.3100, y = 0.6620, location = "Aramis Hammerhand, Deathknell, Tirisfal Glades", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "A Second Home",
            requiredLevel = 8,
            faction = "Horde",
            gameVersions = { forever = true },
            summary = "Shari Stilwell in Brill has directions for you: head west until Tirisfal runs out, and look for Bandarion Keep. Paladins are making a home there. Report to Breton Samuels when you arrive.",
            recap = "Bandarion Keep sits at the far western edge of Tirisfal, where a company of paladins is building a home for itself. Old stone, good walls, and murlocs at the gate. We sorted out the murlocs first. You can't make anywhere a home with murlocs at the gate.\n\nDanitha Morr showed me round and told me what the place could become, and I believed every word. Not everyone in paladin's armor out there is a friend, though. The Tarnished still turn their blades on their own kind. I dealt with a good many of them, and then with their commander, Rudolph Gelhardt.\n\nDanitha had me carry Gelhardt's head to Sylvanas Windrunner, a token of good faith from an order she barely trusts. I'm not sure a severed head builds much trust. Still, it's the thought that counts.",
            quests = {
                { id = 91282, name = "A Second Home", npc = "Shari Stilwell", faction = "Horde", race = "Scourge", mapID = 1420, x = 0.6020, y = 0.5260, location = "Shari Stilwell, Brill, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 91285, name = "Murlocs at the Gates", npc = "Breton Samuels", faction = "Horde", race = "Scourge", mapID = 1420, x = 0.2180, y = 0.4520, location = "Breton Samuels, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 91294, name = "Touring the Grounds", npc = "Breton Samuels", faction = "Horde", race = "Scourge", mapID = 1420, x = 0.2180, y = 0.4520, location = "Breton Samuels, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 91317, name = "The Tarnished", npc = "Danitha Morr", faction = "Horde", race = "Scourge", mapID = 1420, x = 0.2200, y = 0.4460, location = "Danitha Morr, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 95803, name = "A Token of Good Faith", npc = "Danitha Morr", faction = "Horde", mapID = 1420, x = 0.2200, y = 0.4460, location = "Danitha Morr, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "A Lesson in Divinity",
            requiredLevel = 12,
            faction = "Horde",
            gameVersions = { forever = true },
            summary = "Danitha Morr has a lesson for you about doing good for its own sake, with nobody watching and nothing to gain. It begins in the Undercity, where Tanis Alderwood could use a hand.",
            recap = "Danitha Morr holds that a paladin does good because it's good, not because anybody's watching. To make the point, I was sent to the Undercity to help Tanis Alderwood.\n\nTanis needed linen. Ten pieces, to hold his wife together, because she was failing and he was doing what he could. He couldn't work out why a paladin would bother with something that small. Ten linen is a small thing. That was rather the point.\n\nThe bigger lesson came with the Symbol of Life. Out at Venomweb Vale, Deathguard Falgan lay dead for the second time, and I brought him back. The Scarlet Crusade were camped right there with their attack plans for Brill, so I took those too, and the Deathguard were ready before the blow fell.\n\nLinen for a stranger, plans off the Crusade. Turns out it's the same lesson.",
            quests = {
                { id = 94427, name = "A Lesson in Divinity", npc = "Danitha Morr", faction = "Horde", mapID = 1420, x = 0.2200, y = 0.4460, location = "Danitha Morr, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 94434, name = "A Lesson in Divinity", npc = "Tanis Alderwood", faction = "Horde", mapID = 1458, x = 0.6480, y = 0.3860, location = "Tanis Alderwood, Undercity", gameVersions = { forever = true } },
                { id = 94435, name = "A Lesson in Divinity", npc = "Tanis Alderwood", faction = "Horde", mapID = 1458, x = 0.6480, y = 0.3860, location = "Tanis Alderwood, Undercity", gameVersions = { forever = true } },
                { id = 94436, name = "A Lesson in Divinity", npc = "Danitha Morr", faction = "Horde", mapID = 1420, x = 0.2200, y = 0.4460, location = "Danitha Morr, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 94438, name = "A Lesson in Divinity", npc = "Deathguard Billmuth", faction = "Horde", location = "Deathguard Billmuth, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 94440, name = "A Lesson in Divinity", npc = "Deathguard Falgan", faction = "Horde", location = "Deathguard Falgan, Venomweb Vale, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 94441, name = "A Lesson in Divinity", npc = "Deathguard Billmuth", faction = "Horde", location = "Deathguard Billmuth, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
            },
        },
        {
            -- The Alliance paladin's Redemption: Duthorian Rall in Stormwind for
            -- humans, Tiza Battleforge in Ironforge for dwarves. Any trainer's
            -- breadcrumb leads there; one per race is shown, optional, as a
            -- paladin takes only one.
            chapter = "The Tome of Divinity",
            requiredLevel = 12,
            summary = "The senior paladins have been talking about you, and kindly. It's time you were tested on what the Tome of Divinity teaches. Seek Duthorian Rall in Stormwind's Cathedral of Light, or Tiza Battleforge in Ironforge's Hall of Mysteries.",
            recap = "The Tome of Divinity says a paladin is measured by the good done, not just the evil smitten. Then they test you on it, which seems fair.\n\nFirst test: find someone who needs help. The Turners run an orphanage in Stormwind for children the Scourge left without families, and they were short of linen for clothes, so I brought linen. It isn't glorious, but somebody has to, and the children were pleased.\n\nThen they handed me the Symbol of Life and sent me after a paladin named Faulk, who'd held off the enemy so a friend could get away and hadn't gotten away himself. I called on the Light, and Faulk got back up, still set on the enemy's papers, so I fetched those too. Afterward I was taught to bring back the fallen on my own. It still amazes me a little.",
            quests = {
                { id = 2998, name = "Tome of Divinity", npc = "Brother Wilhelm", race = "Human", faction = "Alliance", optional = true, mapID = 1429, x = 0.4100, y = 0.6600, location = "Brother Wilhelm, Elwynn Forest" },
                { id = 3681, name = "Tome of Divinity", npc = "Brandur Ironhammer", race = "Human", faction = "Alliance", optional = true, mapID = 1455, x = 0.2340, y = 0.0620, location = "Brandur Ironhammer, Ironforge" },
                { id = 1642, name = "The Tome of Divinity", npc = "Duthorian Rall", race = "Human", faction = "Alliance", mapID = 1453, x = 0.3940, y = 0.3060, location = "Duthorian Rall, Stormwind" },
                { id = 1643, name = "The Tome of Divinity", npc = "Duthorian Rall", race = "Human", faction = "Alliance", mapID = 1453, x = 0.3940, y = 0.3060, location = "Duthorian Rall, Stormwind" },
                { id = 1644, name = "The Tome of Divinity", npc = "Stephanie Turner", race = "Human", faction = "Alliance", mapID = 1453, x = 0.5640, y = 0.6140, location = "Stephanie Turner, Stormwind" },
                { id = 1780, name = "The Tome of Divinity", npc = "Stephanie Turner", race = "Human", faction = "Alliance", mapID = 1453, x = 0.5640, y = 0.6140, location = "Stephanie Turner, Stormwind" },
                { id = 1781, name = "The Tome of Divinity", npc = "Duthorian Rall", race = "Human", faction = "Alliance", mapID = 1453, x = 0.3940, y = 0.3060, location = "Duthorian Rall, Stormwind" },
                { id = 1786, name = "The Tome of Divinity", npc = "Gazin Tenorm", race = "Human", faction = "Alliance", mapID = 1453, x = 0.3860, y = 0.2660, location = "Gazin Tenorm, Stormwind" },
                { id = 1787, name = "The Tome of Divinity", npc = "Henze Faulk", race = "Human", faction = "Alliance", mapID = 1429, x = 0.7240, y = 0.5140, location = "Henze Faulk, Elwynn Forest" },
                { id = 1788, name = "The Tome of Divinity", npc = "Gazin Tenorm", race = "Human", faction = "Alliance", mapID = 1453, x = 0.3860, y = 0.2660, location = "Gazin Tenorm, Stormwind" },
                { id = 2997, name = "Tome of Divinity", npc = "Azar Stronghammer", race = "Dwarf", faction = "Alliance", optional = true, mapID = 1426, x = 0.4740, y = 0.5200, location = "Azar Stronghammer, Dun Morogh" },
                { id = 2999, name = "Tome of Divinity", npc = "Brandur Ironhammer", race = "Dwarf", faction = "Alliance", optional = true, mapID = 1455, x = 0.2340, y = 0.0620, location = "Brandur Ironhammer, Ironforge" },
                { id = 3000, name = "Tome of Divinity", npc = "Lord Grayson Shadowbreaker", race = "Dwarf", faction = "Alliance", optional = true, mapID = 1453, x = 0.3720, y = 0.3300, location = "Lord Grayson Shadowbreaker, Stormwind" },
                { id = 1646, name = "The Tome of Divinity", npc = "Tiza Battleforge", race = "Dwarf", faction = "Alliance", mapID = 1455, x = 0.2640, y = 0.1200, location = "Tiza Battleforge, Ironforge" },
                { id = 1647, name = "The Tome of Divinity", npc = "Tiza Battleforge", race = "Dwarf", faction = "Alliance", mapID = 1455, x = 0.2640, y = 0.1200, location = "Tiza Battleforge, Ironforge" },
                { id = 1648, name = "The Tome of Divinity", npc = "John Turner", race = "Dwarf", faction = "Alliance", mapID = 1455, x = 0.2120, y = 0.5380, location = "John Turner, Ironforge" },
                { id = 1778, name = "The Tome of Divinity", npc = "John Turner", race = "Dwarf", faction = "Alliance", mapID = 1455, x = 0.2120, y = 0.5380, location = "John Turner, Ironforge" },
                { id = 1779, name = "The Tome of Divinity", npc = "Tiza Battleforge", race = "Dwarf", faction = "Alliance", mapID = 1455, x = 0.2640, y = 0.1200, location = "Tiza Battleforge, Ironforge" },
                { id = 1783, name = "The Tome of Divinity", npc = "Muiredon Battleforge", race = "Dwarf", faction = "Alliance", mapID = 1455, x = 0.2340, y = 0.0840, location = "Muiredon Battleforge, Ironforge" },
                { id = 1784, name = "The Tome of Divinity", npc = "Narm Faulk", race = "Dwarf", faction = "Alliance", mapID = 1426, x = 0.7820, y = 0.5800, location = "Narm Faulk, Dun Morogh" },
                { id = 1785, name = "The Tome of Divinity", npc = "Muiredon Battleforge", race = "Dwarf", faction = "Alliance", mapID = 1455, x = 0.2340, y = 0.0840, location = "Muiredon Battleforge, Ironforge" },
            },
        },
        {
            chapter = "The Moonsilver Blade",
            requiredLevel = 18,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown). The Horde's
            -- chapter: the Alliance's challenges are on The Test of Righteousness.
            legacyChallenges = {
                { 61997, 63981 },  -- Novice Paladin (level 25)
            },
            faction = "Horde",
            gameVersions = { forever = true },
            summary = "Danitha Morr sees a chance for Bandarion Keep to prove its worth to the Horde: two Earthen Ring travelers have gone missing in Silverpine Forest. Go to the Sepulcher and ask Trevan Rol what's known.",
            recap = "Two Earthen Ring travelers had gone missing in Silverpine. The keep saw a chance to prove itself to the Horde. I saw two people who needed finding. Either way, I went.\n\nFenris Isle held half the answer. One of the travelers lay dead. The other, Lumina Windsinger, was locked up in Fenris Keep. I took the key off the gnolls, opened the door, and we fought our way out together. Lumina is a Windshaper. You should see what a Windshaper does to a gnoll.\n\nA worgen had struck them on the road, Lumina said, and one of those beasts would not stay dead. That calls for a special sort of blade. Ott in Tarren Mill forged it while I stood by, and I'll say this for Ott: the talent is badly underrated.\n\nThen I went looking for Old Fire-Eye. Some things will stay dead if you ask them properly.",
            quests = {
                { id = 91858, name = "Diplomatic Incident", npc = "Danitha Morr", faction = "Horde", race = "Scourge", mapID = 1420, x = 0.2200, y = 0.4460, location = "Danitha Morr, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 91859, name = "A Curious Pair", npc = "Trevan Rol", faction = "Horde", race = "Scourge", mapID = 1421, x = 0.4340, y = 0.4100, location = "Trevan Rol, The Sepulcher, Silverpine Forest", gameVersions = { forever = true } },
                { id = 91860, name = "A Grim Fate", npc = "Deathguard Baldren", faction = "Horde", race = "Scourge", mapID = 1421, x = 0.4560, y = 0.4180, location = "Deathguard Baldren, The Sepulcher, Silverpine Forest", gameVersions = { forever = true } },
                { id = 91861, name = "Into Fenris Keep", faction = "Horde", race = "Scourge", mapID = 1421, x = 0.6500, y = 0.3420, location = "Fenris Isle, Silverpine Forest", gameVersions = { forever = true } },
                { id = 91862, name = "Lumina Windsinger", npc = "Lumina Windsinger", faction = "Horde", race = "Scourge", mapID = 1421, x = 0.6570, y = 0.2740, location = "Lumina Windsinger, Fenris Keep, Silverpine Forest", gameVersions = { forever = true } },
                { id = 96204, name = "The Windshaper's Wrath", npc = "Lumina Windsinger", faction = "Horde", race = "Scourge", mapID = 1421, x = 0.6570, y = 0.2740, location = "Lumina Windsinger, Fenris Keep, Silverpine Forest", gameVersions = { forever = true } },
                { id = 95034, name = "The Debt", npc = "Lumina Windsinger", faction = "Horde", race = "Scourge", mapID = 1421, x = 0.4320, y = 0.4100, location = "Lumina Windsinger, The Sepulcher, Silverpine Forest", gameVersions = { forever = true } },
                { id = 95036, name = "A Moon-Kissed Blade", npc = "Lumina Windsinger", faction = "Horde", race = "Scourge", mapID = 1421, x = 0.4320, y = 0.4100, location = "Lumina Windsinger, The Sepulcher, Silverpine Forest", gameVersions = { forever = true } },
                { id = 95111, name = "An Underrated Talent", npc = "Trevan Rol", faction = "Horde", race = "Scourge", mapID = 1421, x = 0.4340, y = 0.4100, location = "Trevan Rol, The Sepulcher, Silverpine Forest", gameVersions = { forever = true } },
                { id = 95125, name = "Ott's Masterwork", npc = "Ott", faction = "Horde", race = "Scourge", mapID = 1424, x = 0.6040, y = 0.2600, location = "Ott, Tarren Mill, Hillsbrad Foothills", gameVersions = { forever = true } },
                { id = 95126, name = "The Moonsilver Blade", npc = "Ott", faction = "Horde", race = "Scourge", mapID = 1424, x = 0.6040, y = 0.2600, location = "Ott, Tarren Mill, Hillsbrad Foothills", gameVersions = { forever = true } },
                { id = 95140, name = "Old Fire-Eye", npc = "Lumina Windsinger", faction = "Horde", mapID = 1421, x = 0.4320, y = 0.4100, location = "Lumina Windsinger, The Sepulcher, Silverpine Forest", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "The Tome of Valor",
            requiredLevel = 20,
            faction = "Alliance",
            summary = "Duthorian Rall at Stormwind's Cathedral of Light has a tome for you, and a question to go with it: when evil walks into your lands, will you be strong enough? Rall means to find out.",
            recap = "Duthorian Rall teaches at the Cathedral of Light, and Rall's view is that having the Light with you is the easy part. The hard part is what you do when evil walks into your lands and you're the one standing there.\n\nSo Rall sent me to Westfall, to Daphne Stilwell, and the Defias picked that very afternoon to come for her. They came in waves. The rule was simple: she lives and I live, or the test is failed. Nobody gets to fall over and try again.\n\nI won't pretend it was tidy. The Defias don't fight fair, and there were more of them than I'd have liked. But I stayed in front of her and kept the Light going, and when it was over we were both still standing.\n\nThat, apparently, is valor. I'd have called it a long afternoon. I suppose it can be both.",
            quests = {
                { id = 1793, name = "The Tome of Valor", npc = "Duthorian Rall", faction = "Alliance", mapID = 84, x = 0.3981, y = 0.2980, location = "Duthorian Rall, Stormwind" },
                { id = 1649, name = "The Tome of Valor", npc = "Daphne Stilwell", faction = "Alliance", mapID = 52, x = 0.4175, y = 0.8913, location = "Daphne Stilwell, Westfall" },
                { id = 1650, name = "The Tome of Valor", npc = "Duthorian Rall", faction = "Alliance", mapID = 84, x = 0.3981, y = 0.2980, location = "Duthorian Rall, Stormwind" },
                { id = 1651, name = "The Tome of Valor", npc = "Daphne Stilwell", faction = "Alliance", mapID = 52, x = 0.4175, y = 0.8913, location = "Daphne Stilwell, Westfall" },
                { id = 1652, name = "The Tome of Valor", npc = "Daphne Stilwell", faction = "Alliance", mapID = 52, x = 0.4175, y = 0.8913, location = "Daphne Stilwell, Westfall" },
            },
        },
        {
            chapter = "The Test of Righteousness",
            requiredLevel = 20,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown). The Alliance's
            -- chapter: the Horde has The Moonsilver Blade and A Paladin's Steed.
            legacyChallenges = {
                { 61997, 63981 },  -- Novice Paladin (level 25)
                { 61998, 63982 },  -- Experienced Paladin (level 45)
            },
            faction = "Alliance",
            summary = "Your trainer has another test for you, and it waits at Jordan Stilwell's forge, just outside the gates of Ironforge. Jordan needs a paladin who doesn't mind a long road and a heavy pack.",
            recap = "Jordan Stilwell works a forge outside the gates of Ironforge, and Jordan's idea of a test is a shopping list. Lumber, ore, a Kor gem, and Jordan's own smithing hammer, which was somehow anywhere but with Jordan.\n\nI'll spare you the roads. There were a great many roads. The gem alone came to me corrupted and had to go all the way to Darkshore to be made clean.\n\nBut I stood by the anvil when it all came together, and I watched Jordan make Verigan's Fist. They say the Light is in all honest work. I'd believed that in a general sort of way. Standing at that forge, I believed it properly.\n\nRighteousness, it turns out, is mostly carrying things and not complaining. I managed one of the two.",
            quests = {
                { id = 1653, name = "The Test of Righteousness", npc = "Duthorian Rall", faction = "Alliance", afterQuest = 1652, mapID = 84, x = 0.3981, y = 0.2980, location = "Duthorian Rall, Stormwind" },
                { id = 1654, name = "The Test of Righteousness", npc = "Jordan Stilwell", faction = "Alliance", mapID = 27, x = 0.5249, y = 0.3692, location = "Jordan Stilwell, Dun Morogh" },
                { id = 1655, name = "Bailor's Ore Shipment", npc = "Bailor Stonehand", faction = "Alliance", mapID = 48, x = 0.3595, y = 0.4491, location = "Bailor Stonehand, Loch Modan" },
                { id = 1442, name = "Seeking the Kor Gem", npc = "Thundris Windweaver", faction = "Alliance", mapID = 62, x = 0.3740, y = 0.4013, location = "Thundris Windweaver, Auberdine, Darkshore" },
                { id = 1806, name = "The Test of Righteousness", npc = "Jordan Stilwell", faction = "Alliance", mapID = 27, x = 0.5249, y = 0.3692, location = "Jordan Stilwell, Dun Morogh" },
            },
        },
        {
            -- WoW Forever keeps Season of Discovery's Divine Storm chain and gives
            -- the Cloak of the Divine Storm instead of the rune. From WoW
            -- Handbook's guide (wowhandbook.com/news/cloak-of-the-divine-storm-
            -- paladin-guide, updated 2026-12-07) and Wowhead's WoW Forever quests.
            chapter = "The Divine Storm",
            requiredLevel = 22,
            faction = "Alliance",
            gameVersions = { forever = true },
            summary = "At the top of the Tower of Althalaxx in northern Darkshore, a strange orb sits where the cult left it. Delgren the Purifier at Maestra's Post will want to see it, and getting rid of it will take you across the sea and back.",
            recap = "There was an orb at the top of the Tower of Althalaxx, the kind of thing a cult leaves behind when it has to leave in a hurry. I carried it to Delgren the Purifier at Maestra's Post, who didn't like the look of it and sent me to Stormwind for advice.\n\nKatherine the Pure, in the Cathedral of Light, didn't like it either, and sent me down to the warlocks under the Slaughtered Lamb for a second opinion. Ursula Deline knew what it was and how to be rid of it, for a price: fourteen bags of Summoner's Salt from the Blackrock Summoners in Redridge.\n\nThe orb had to be broken on the Spear of Mannoroth in Demon Fall Canyon, with motes of Mannoroth taken from the demons there. It shattered. I brought the shards back to Delgren, and Delgren gave me something for the trouble: the Cloak of the Divine Storm.",
            quests = {
                { id = 78088, name = "A Strange Artifact", faction = "Alliance", mapID = 1439, x = 0.5620, y = 0.2650, location = "the top of the Tower of Althalaxx, Darkshore", gameVersions = { forever = true } },
                { id = 78089, name = "Advice From Stormwind", npc = "Delgren the Purifier", faction = "Alliance", mapID = 1440, x = 0.2620, y = 0.3850, location = "Delgren the Purifier, Maestra's Post, Ashenvale", gameVersions = { forever = true } },
                { id = 78090, name = "A Second Opinion", npc = "Katherine the Pure", faction = "Alliance", mapID = 1453, x = 0.4850, y = 0.4920, location = "Katherine the Pure, the Cathedral of Light, Stormwind", gameVersions = { forever = true } },
                { id = 78091, name = "Earning Your Salt", npc = "Ursula Deline", faction = "Alliance", mapID = 1453, x = 0.4000, y = 0.8420, location = "Ursula Deline, the Slaughtered Lamb, Stormwind", gameVersions = { forever = true } },
                { id = 78092, name = "It Must Be Destroyed", npc = "Ursula Deline", faction = "Alliance", mapID = 1453, x = 0.4000, y = 0.8420, location = "Ursula Deline, the Slaughtered Lamb, Stormwind", gameVersions = { forever = true } },
                { id = 78093, name = "Return to Delgren", faction = "Alliance", mapID = 1440, x = 0.8945, y = 0.7705, location = "the Spear of Mannoroth, Demon Fall Canyon, Ashenvale", gameVersions = { forever = true } },
            },
        },
        {
            -- The Alliance paladin's warhorse: Duthorian Rall gives it freely, for
            -- now. Arthur the Faithful and Brandur Ironhammer send paladins to him;
            -- both breadcrumbs are optional, as a paladin takes only one.
            chapter = "The Tome of Nobility",
            requiredLevel = 40,
            summary = "Your dedication hasn't gone unnoticed. Duthorian Rall in Stormwind's Cathedral of Light has more lessons for you, and maybe more than lessons. Take them seriously.",
            recap = "Duthorian Rall called me back to the Cathedral and said I'd earned a great gift. Then came the warning: for now it was given freely, but one day the same gift would be a much greater challenge for any paladin who wanted it. I said thank you and meant it.\n\nThe gift was a warhorse, summoned by the Light whenever I need one. The paladin who sent me to Duthorian told me not to let my status make me arrogant, which, from up in the saddle, is harder than it sounds.",
            quests = {
                { id = 4485, name = "The Tome of Nobility", npc = "Arthur the Faithful", faction = "Alliance", optional = true, mapID = 1453, x = 0.3840, y = 0.3240, location = "Arthur the Faithful, Stormwind" },
                { id = 4486, name = "The Tome of Nobility", npc = "Brandur Ironhammer", faction = "Alliance", optional = true, mapID = 1455, x = 0.2340, y = 0.0620, location = "Brandur Ironhammer, Ironforge" },
                { id = 1661, name = "The Tome of Nobility", npc = "Duthorian Rall", faction = "Alliance", mapID = 1453, x = 0.3940, y = 0.3060, location = "Duthorian Rall, Stormwind" },
            },
        },
        {
            chapter = "A Paladin's Steed",
            requiredLevel = 40,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown). The Horde's
            -- chapter: the Alliance's is on The Test of Righteousness.
            legacyChallenges = {
                { 61998, 63982 },  -- Experienced Paladin (level 45)
            },
            faction = "Horde",
            gameVersions = { forever = true },
            summary = "A summons from Danitha Morr: come home to Bandarion Keep. You've covered a lot of ground in the Light's service by now, and Danitha has noticed. So, it seems, have your boots.",
            recap = "Danitha Morr called me home to Bandarion Keep, and for once it wasn't to send me off somewhere else. It was to give me something.\n\nA paladin's warhorse isn't bought at a stable. It's consecrated for battle, and it comes when you call. Danitha taught me how. The first time mine appeared, I just stood and looked at it for a while. They say a paladin's steed is as fearless as the paladin it carries. In my experience, the horse has the better claim.\n\nI've walked a great many roads in the Light's service, and I'd walk every one of them again. I'd simply rather not, now that there's a horse.",
            quests = {
                { id = 97022, name = "Report to Danitha", faction = "Horde", gameVersions = { forever = true } },
                { id = 94971, name = "A Paladin's Steed", npc = "Danitha Morr", faction = "Horde", mapID = 1420, x = 0.2200, y = 0.4460, location = "Danitha Morr, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
            },
        },
        {
            -- The paladin's Sunken Temple quest: a Holy Mightstone forged from
            -- inert scourgestones at Chillwind Camp.
            chapter = "Forging the Mightstone",
            requiredLevel = 50,
            summary = "Commander Ashlam Valorfist has sent out a call for a paladin of purity and valor. Lord Grayson Shadowbreaker passes it to you: find the commander at Chillwind Camp in the Western Plaguelands.",
            recap = "Commander Ashlam Valorfist runs Chillwind Camp and doesn't hand out trust on the first day. First I gathered scourgestones off the undead for High Priest Thel'danis at Uther's Tomb, who purged the evil out of them. Thel'danis warned me the work draws every undead for miles, and wasn't worried about me, which I chose to take as a compliment.\n\nThe inert stone went back to Valorfist, and with it came the plan: forge the stones into a weapon to break the Scourge's ranks. Only the trolls in the Sunken Temple carry the right magic, in their voodoo feathers, so down I went. Valorfist claimed to have known all along that I wouldn't let them down. The Holy Mightstone I came back with was worth the trip.",
            quests = {
                { id = 8415, name = "Chillwind Point", npc = "Lord Grayson Shadowbreaker", faction = "Alliance", mapID = 1453, x = 0.3720, y = 0.3300, location = "Lord Grayson Shadowbreaker, Stormwind" },
                { id = 8414, name = "Dispelling Evil", npc = "Commander Ashlam Valorfist", faction = "Alliance", mapID = 1422, x = 0.4280, y = 0.8400, location = "Commander Ashlam Valorfist, Western Plaguelands" },
                { id = 8416, name = "Inert Scourgestones", npc = "High Priest Thel'danis", faction = "Alliance", mapID = 1422, x = 0.5180, y = 0.8240, location = "High Priest Thel'danis, Western Plaguelands" },
                { id = 8418, name = "Forging the Mightstone", npc = "Commander Ashlam Valorfist", faction = "Alliance", instance = "dungeon", mapID = 1422, x = 0.4280, y = 0.8400, location = "Commander Ashlam Valorfist, Western Plaguelands" },
            },
        },
        {
            chapter = "The Charger",
            requiredLevel = 60,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown).
            legacyChallenges = {
                { 61999, 63983 },  -- Master Paladin (level 60)
            },
            summaryAlliance = "Your trainer sends you to Lord Grayson Shadowbreaker in Stormwind's Cathedral District. Grayson keeps an old rite for paladins who have carried the Light a long way. It asks a great deal, and Grayson will want to see you're ready.",
            summaryHorde = "Danitha Morr has sent for you again. Your warhorse has carried you a long way, but the order keeps an older rite for paladins who have proven themselves, and Danitha thinks it's your turn. Bandarion Keep, then.",
            recapAlliance = "Lord Grayson Shadowbreaker doesn't hand out horses. A paladin's charger is a spirit, and you earn it.\n\nYou also pay for it, which nobody mentions at the start. A hundred and fifty gold for a censer to cleanse Terrordale. A hundred and fifty more for barding. Fifty more to Merideth Carlson in Southshore for the horse feed, that fifty being to soothe her ruffled sensibilities. Nobody had told me sensibilities came so dear.\n\nThe part worth telling happened under Scholomance, in the Great Ossuary. I used the scryer, judged the spirits it raised, and then Death Knight Darkreaver came for me. He had the soul of a fallen charger, and he did not intend to give it up. He gave it up.\n\nThe charger came to me redeemed. Three hundred and fifty gold, all told. Worth every coin.",
            recapHorde = "A charger is a spirit, not a purchase. Nobody mentions the bill.\n\nA hundred and fifty gold for a censer to cleanse Terrordale. A hundred and fifty more to Ott for the barding, and worth it. Then fifty to Nathanos Blightcaller for the horse feed, the fifty being for his time. Nathanos values his time very highly.\n\nThe part worth telling happened under Scholomance, in the Great Ossuary. I used the scryer, judged the spirits it raised, and then Death Knight Darkreaver came for me. He was holding the soul of a fallen charger. The rite's last step is called Justice and Retribution, and I gave Darkreaver plenty of both.\n\nThe charger answered me after that. It has every time since.",
            quests = {
                { id = 97174, name = "A Worthy Endeavor", faction = "Horde", gameVersions = { forever = true } },
                { id = 97175, name = "Due Sacrifice", npc = "Danitha Morr", faction = "Horde", mapID = 1420, x = 0.2200, y = 0.4460, location = "Danitha Morr, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 97177, name = "Acts of Mercy", npc = "Zayus", faction = "Horde", mapID = 1454, x = 0.3540, y = 0.8720, location = "Zayus, Orgrimmar", gameVersions = { forever = true } },
                { id = 97176, name = "Exorcising Terrordale", npc = "Danitha Morr", faction = "Horde", mapID = 1420, x = 0.2200, y = 0.4460, location = "Danitha Morr, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 97178, name = "Ott of Tarren Mill", faction = "Horde", gameVersions = { forever = true } },
                { id = 97179, name = "Collection of Goods", npc = "Ott", faction = "Horde", mapID = 1424, x = 0.6040, y = 0.2600, location = "Ott, Tarren Mill, Hillsbrad Foothills", gameVersions = { forever = true } },
                { id = 97180, name = "Ott's Finest Work", npc = "Ott", faction = "Horde", mapID = 1424, x = 0.6040, y = 0.2600, location = "Ott, Tarren Mill, Hillsbrad Foothills", gameVersions = { forever = true } },
                { id = 97182, name = "An Offering of Vengeance", npc = "Danitha Morr", faction = "Horde", mapID = 1420, x = 0.2200, y = 0.4460, location = "Danitha Morr, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 97186, name = "Manna-Enriched Horse Feed", npc = "Nathanos Blightcaller", faction = "Horde", mapID = 1423, x = 0.2640, y = 0.7480, location = "Nathanos Blightcaller, Eastern Plaguelands", gameVersions = { forever = true } },
                { id = 97183, name = "Blessed Arcanite Barding", npc = "Ancient Equine Spirit", faction = "Horde", mapID = 236, x = 0.3084, y = 0.3982, location = "Ancient Equine Spirit, Dire Maul", gameVersions = { forever = true } },
                { id = 97184, name = "The Divination Scryer", npc = "Danitha Morr", faction = "Horde", mapID = 1420, x = 0.2200, y = 0.4460, location = "Danitha Morr, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 97185, name = "Justice and Retribution", npc = "Danitha Morr", faction = "Horde", mapID = 1420, x = 0.2200, y = 0.4460, location = "Danitha Morr, Bandarion Keep, Tirisfal Glades", gameVersions = { forever = true } },
                { id = 7638, name = "Lord Grayson Shadowbreaker", npc = "Duthorian Rall", faction = "Alliance", mapID = 84, x = 0.3981, y = 0.2980, location = "Duthorian Rall, Stormwind" },
                { id = 7637, name = "Emphasis on Sacrifice", npc = "Lord Grayson Shadowbreaker", faction = "Alliance", mapID = 84, x = 0.3714, y = 0.3326, location = "Lord Grayson Shadowbreaker, Stormwind" },
                { id = 7639, name = "To Show Due Judgment", npc = "High Priest Rohan", faction = "Alliance", mapID = 87, x = 0.2323, y = 0.0719, location = "High Priest Rohan, Ironforge" },
                { id = 7640, name = "Exorcising Terrordale", npc = "Lord Grayson Shadowbreaker", faction = "Alliance", mapID = 84, x = 0.3714, y = 0.3326, location = "Lord Grayson Shadowbreaker, Stormwind" },
                { id = 7641, name = "The Work of Grimand Elmore", npc = "Lord Grayson Shadowbreaker", faction = "Alliance", mapID = 84, x = 0.3714, y = 0.3326, location = "Lord Grayson Shadowbreaker, Stormwind" },
                { id = 7642, name = "Collection of Goods", npc = "Grimand Elmore", faction = "Alliance", mapID = 84, x = 0.5176, y = 0.1207, location = "Grimand Elmore, Stormwind" },
                { id = 7648, name = "Grimand's Finest Work", npc = "Grimand Elmore", faction = "Alliance", mapID = 84, x = 0.5176, y = 0.1207, location = "Grimand Elmore, Stormwind" },
                { id = 7643, name = "Ancient Equine Spirit", npc = "Lord Grayson Shadowbreaker", faction = "Alliance", mapID = 84, x = 0.3714, y = 0.3326, location = "Lord Grayson Shadowbreaker, Stormwind" },
                { id = 7645, name = "Manna-Enriched Horse Feed", npc = "Merideth Carlson", faction = "Alliance", mapID = 25, x = 0.5219, y = 0.5548, location = "Merideth Carlson, Southshore, Hillsbrad Foothills" },
                { id = 7644, name = "Blessed Arcanite Barding", npc = "Ancient Equine Spirit", faction = "Alliance", mapID = 236, x = 0.3084, y = 0.3982, location = "Ancient Equine Spirit, Dire Maul" },
                { id = 7646, name = "The Divination Scryer", npc = "Lord Grayson Shadowbreaker", faction = "Alliance", mapID = 84, x = 0.3714, y = 0.3326, location = "Lord Grayson Shadowbreaker, Stormwind" },
                { id = 7647, name = "Judgment and Redemption", npc = "Lord Grayson Shadowbreaker", faction = "Alliance", mapID = 84, x = 0.3714, y = 0.3326, location = "Lord Grayson Shadowbreaker, Stormwind" },
            },
        },
    },
}
