local addonName, SM = ...

-- =============================================================================
-- Classic warlock quests
-- Curated identity chains: iconic abilities, tools, weapons, and mounts.
-- =============================================================================

SM.ClassicWarlockQuestData = {
    title = "The Binding",
    description = "Warlock trainers do not offer power freely. They give names, errands, and circles, then ask whether you can bind what answers.\n\nBegin with the first summons and follow the darker lessons through demons, tomes, mounts, and bargains that always ask for more than coin.",
    zone = "Capital Cities / The Barrens / Burning Steppes / Dire Maul",
    -- Each race's first imp is summoned near home.
    zoneByRace = {
        Human = "Elwynn Forest / The Barrens / Burning Steppes / Dire Maul",
        Gnome = "Dun Morogh / The Barrens / Burning Steppes / Dire Maul",
        Orc = "Durotar / The Barrens / Burning Steppes / Dire Maul",
        Scourge = "Tirisfal Glades / The Barrens / Burning Steppes / Dire Maul",
    },
    expansion = "Classic",
    class = "WARLOCK",
    gameVersions = { classicEra = true, tbc = true },
    color = { 0.53, 0.53, 0.93 },
    icon = 136145,
    adventureCoverTexture = 131835, -- Dire Maul: Dreadsteed of Xoroth ritual finale
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 1685, name = "Gakin's Summons", npc = "Remen Marcot", faction = "Alliance", mapID = 37, x = 0.4449, y = 0.6627, location = "Remen Marcot, Elwynn Forest" },
    startMapID = 84,
    startX = 0.2600,
    startY = 0.7800,

    chapterIcons = {
        ["Voidwalker"] = 136221,
        ["Succubus"] = 136220,
        ["Felhunter"] = 136217,
        ["Felsteed"] = 136103,
        ["Dreadsteed"] = 136103,
        ["Imp"] = "Interface\\Icons\\spell_shadow_summonimp",  -- Summon Imp
        ["Love's Gift"] = "Interface\\Icons\\spell_shadow_summonsuccubus",  -- Summon Succubus
        ["The Orb of Soran'ruk"] = "Interface\\Icons\\inv_misc_orb_03",  -- Orb of Soran'ruk
        ["A Noble Brew"] = "Interface\\Icons\\inv_helmet_14",  -- Dread Mage Hat
        ["Enchanted Gold Bloodrobe"] = "Interface\\Icons\\inv_chest_cloth_25",  -- Enchanted Gold Bloodrobe
        ["The Orb of Orahil"] = "Interface\\Icons\\inv_staff_12",  -- Staff of Dar'Orahil
        ["Inferno"] = "Interface\\Icons\\spell_shadow_summoninfernal",  -- Inferno
        ["Trolls of a Feather"] = "Interface\\Icons\\inv_sword_48",  -- Soul Harvester
        ["Ritual of Doom"] = "Interface\\Icons\\spell_shadow_antimagicshell",  -- Ritual of Doom
    },

    npcDisplayIDs = {
        -- Quest givers' models from the cmangos Classic database.
        ["Remen Marcot"] = 4866,
        ["Lago Blackwrench"] = 4865,
        ["Gakin the Darkbinder"] = 4867,
        ["Ophek"] = 1654,
        ["Godrick Farsan"] = 4020,
        ["Takar the Seer"] = 4928,
        ["Krom Stoutarm"] = 4988,
        ["Demisette Cloyce"] = 1469,
        ["Kaal Soulreaper"] = 2675,
        ["Mor'zul Bloodbringer"] = 14565,
        ["Gorzeeki Wildeyes"] = 14566,
        ["Lord Banehollow"] = 8611,
        ["Spackle Thornberry"] = 3316,
        -- Added givers' models from the cmangos Classic database.
        ["Drusilla La Salle"] = 3345,
        ["Alamar Grimm"] = 1930,
        ["Venya Marthand"] = 3944,
        ["Ruzan"] = 4209,
        ["Gan'rul Bloodeye"] = 4492,
        ["Cazul"] = 4545,
        ["Zankaja"] = 4546,
        ["Gazrog"] = 3846,
        ["Ken'zigla"] = 4105,
        ["Grunt Logmar"] = 4547,
        ["Grunt Dogran"] = 4544,
        ["Doan Karhan"] = 4931,
        ["Zardeth of the Black Claw"] = 1765,
        ["Briarthorn"] = 3116,
        ["Zevrost"] = 1326,
        ["Menara Voidrender"] = 4948,
        ["Xizk Goodstitch"] = 7177,
        ["Acolyte Wytula"] = 4943,
        ["Acolyte Magaz"] = 4941,
        ["Tabetha"] = 5375,
        ["Niby the Almighty"] = 14532,
        ["Impsy"] = 4449,
        ["Thistleheart"] = 3115,
        ["Daio the Decrepit"] = 14531,
    },

    chapters = {
        {
            -- The imp (levels 1 to 4): each starting area's trainer has a test first.
            chapter = "Imp",
            requiredLevel = 1,
            summary = "Your first warlock trainer won't teach you a thing until you've proven you can handle yourself. There's an errand first, and an imp at the end of it.",
            recap = "My first teacher wanted proof before teaching me anything, and with warlocks, proof usually comes from something that used to be alive. Every trainer has a test like that, whether it's skulls from the dead, heads of vile familiars, feather charms off troll novices or a book stolen back from the Defias. Mine was no different, and I brought back exactly what was asked for.\n\nThe reward was the imp. Everyone warns you not to be fooled by its size, as if being small ever stopped anything from being dangerous. It's a ball of fire with opinions, and it has never once kept one to itself. We get along well enough, which is to say it hasn't set me alight yet.",
            quests = {
                { id = 1598, name = "The Stolen Tome", npc = "Drusilla La Salle", race = "Human", faction = "Alliance", mapID = 1429, x = 0.4980, y = 0.4260, location = "Drusilla La Salle, Elwynn Forest" },
                { id = 1599, name = "Beginnings", npc = "Alamar Grimm", race = "Gnome", faction = "Alliance", mapID = 1426, x = 0.2860, y = 0.6620, location = "Alamar Grimm, Dun Morogh" },
                { id = 1470, name = "Piercing the Veil", npc = "Venya Marthand", race = "Scourge", faction = "Horde", mapID = 1420, x = 0.3100, y = 0.6620, location = "Venya Marthand, Tirisfal Glades" },
                { id = 1485, name = "Vile Familiars", npc = "Ruzan", race = "Orc", faction = "Horde", mapID = 1411, x = 0.4240, y = 0.6900, location = "Ruzan, Durotar" },
                { id = 1499, name = "Vile Familiars", npc = "Ruzan", race = "Orc", faction = "Horde", optional = true, afterQuest = 1485, mapID = 1411, x = 0.4240, y = 0.6900, location = "Ruzan, Durotar" },
            },
        },
        {
            chapter = "Voidwalker",
            requiredLevel = 10,
            summary = "Your trainer passes along a summons from a warlock in the city. It's time you called something out of the void and put it to work. It won't want to. They never do.",
            recap = "Every warlock remembers their first voidwalker. Mine came out of the dark looking about as pleased as you'd expect.\n\nFirst my teacher sent me to fetch something the summoning couldn't be done without. Teachers like mine are never in a hurry to tell you why. I fetched it.\n\nThen the binding. You call, and something big and blue and hollow comes through and makes it plain it would rather not work for you. That's the part nobody can teach. You subdue it. You keep at it until it stops arguing and starts listening.\n\nIt's been with me ever since. Doesn't eat, doesn't sleep, doesn't talk. Stands between me and whatever's angry, takes the beating and never once asks about wages. I'd call it a friend, but I don't think it would know what to do with that.",
            quests = {
                { id = 1685, name = "Gakin's Summons", npc = "Remen Marcot", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 37, x = 0.4449, y = 0.6627, location = "Remen Marcot, Elwynn Forest" },
                { id = 1715, name = "The Slaughtered Lamb", npc = "Lago Blackwrench", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 87, x = 0.4763, y = 0.0926, location = "Lago Blackwrench, Ironforge" },
                { id = 1688, name = "Surena Caledon", npc = "Gakin the Darkbinder", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 84, x = 0.2525, y = 0.7856, location = "Gakin the Darkbinder, Stormwind" },
                { id = 1689, name = "The Binding", npc = "Gakin the Darkbinder", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 84, x = 0.2525, y = 0.7856, location = "Gakin the Darkbinder, Stormwind" },
                { id = 1478, name = "Halgar's Summons", npc = "Ageron Kargal", race = "Scourge", faction = "Horde", mapID = 18, x = 0.6162, y = 0.5268, location = "Ageron Kargal, Tirisfal Glades" },
                { id = 1473, name = "Creature of the Void", npc = "Carendin Halgar", race = "Scourge", faction = "Horde", mapID = 90, x = 0.8506, y = 0.2599, location = "Carendin Halgar, Undercity" },
                { id = 1471, name = "The Binding", npc = "Carendin Halgar", race = "Scourge", faction = "Horde", mapID = 90, x = 0.8506, y = 0.2599, location = "Carendin Halgar, Undercity" },
                { id = 1506, name = "Gan'rul's Summons", npc = "Ophek", race = "Orc", faction = "Horde", mapID = 1, x = 0.5437, y = 0.4129, location = "Ophek, Durotar" },
                { id = 1501, name = "Creature of the Void", npc = "Gan'rul Bloodeye", race = "Orc", faction = "Horde", mapID = 85, x = 0.4825, y = 0.4528, location = "Gan'rul Bloodeye, Orgrimmar" },
                { id = 1504, name = "The Binding", npc = "Gan'rul Bloodeye", race = "Orc", faction = "Horde", mapID = 85, x = 0.4825, y = 0.4528, location = "Gan'rul Bloodeye, Orgrimmar" },
            },
        },
        {
            chapter = "Succubus",
            requiredLevel = 20,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown).
            legacyChallenges = {
                { 62009, 63993 },  -- Novice Warlock (level 25)
            },
            summary = "Your trainer thinks you're ready for a subtler demon than the voidwalker. A succubus takes more than a strong will to bind, and your trainer knows who can tell you what else it takes. Subtle things rarely come cheap.",
            recapAlliance = "Gakin the Darkbinder is a patient teacher, as long as you don't mind being sent across the sea for your lessons.\n\nA succubus needs the right focus, and Gakin sent me to Takar the Seer in the Barrens to learn what it was. Takar sent me north into Ashenvale for heartswood. I came back with it, and Gakin turned it into the Heartswood Core.\n\nThen the circle. I called, and a succubus answered. They always look you over first, as though they're the ones doing the choosing. She looked. I subdued her. We've had an understanding ever since.\n\nShe's charming, vicious and doesn't like me one bit, and I wouldn't trade her for any bodyguard in Stormwind. You always know where you stand with a demon. Usually it's slightly too close.",
            recapHorde = "For a succubus you need hearts. Pure ones. That narrows the field more than you'd think.\n\nGodrick Farsan in the Temple of the Damned gave me two names: Dalin Forgewright and Corma Villard. I came back with their hearts. I didn't ask what made them pure, and they weren't in a position to tell me.\n\nThen the circle. I called, and a succubus came through and looked me up and down as though she were the one doing the hiring. They all do, the first time. I subdued her, which is the polite word for it, and since then she's been the most charming thing in my employ.\n\nPeople ask whether she's dangerous. Of course she is. That's rather the point of her.",
            quests = {
                { id = 1472, name = "Devourer of Souls", npc = "Carendin Halgar", race = "Scourge", faction = "Horde", mapID = 90, x = 0.8506, y = 0.2599, location = "Carendin Halgar, Undercity" },
                { id = 1476, name = "Hearts of the Pure", npc = "Godrick Farsan", race = "Scourge", faction = "Horde", mapID = 90, x = 0.8481, y = 0.1483, location = "Godrick Farsan, Undercity" },
                { id = 1474, name = "The Binding", npc = "Carendin Halgar", race = "Scourge", faction = "Horde", mapID = 90, x = 0.8506, y = 0.2599, location = "Carendin Halgar, Undercity" },
                { id = 1717, name = "Gakin's Summons", npc = "Lago Blackwrench", faction = "Alliance", optional = true, mapID = 87, x = 0.4680, y = 0.1060, location = "Lago Blackwrench, Ironforge" },
                { id = 1716, name = "Devourer of Souls", npc = "Gakin the Darkbinder", faction = "Alliance", mapID = 84, x = 0.2525, y = 0.7856, location = "Gakin the Darkbinder, Stormwind" },
                { id = 1738, name = "Heartswood", npc = "Takar the Seer", faction = "Alliance", mapID = 10, x = 0.4931, y = 0.5710, location = "Takar the Seer, The Barrens" },
                { id = 1739, name = "The Binding", npc = "Gakin the Darkbinder", faction = "Alliance", mapID = 84, x = 0.2525, y = 0.7856, location = "Gakin the Darkbinder, Stormwind" },
            },
        },
        {
            -- The Orgrimmar succubus (level 20): Gan'rul Bloodeye's chain, for every
            -- Horde warlock but the Forsaken, who bind theirs in the Undercity.
            chapter = "Love's Gift",
            requiredLevel = 20,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown). The Orgrimmar
            -- chapter: the Forsaken's is on Succubus.
            legacyChallenges = {
                { 62009, 63993 },  -- Novice Warlock (level 25)
            },
            faction = "Horde",
            summary = "Gan'rul Bloodeye in Orgrimmar's Cleft of Shadow thinks you're ready to summon a succubus. A succubus answers only to a token of great devotion and love, and old blind Cazul may know where such a thing can be found.",
            recap = "A succubus can only be baited with something that stands for great devotion and love, and Gan'rul Bloodeye left the finding of it to me. Blind Cazul pointed me to Zankaja, who was waiting in the bluffs of Orgrimmar for a mate who hadn't come home. Dogran had been posted to the Barrens, and no word had come since.\n\nI followed his trail from the Crossroads to Camp Taurajo, carrying a healing draught from Ken'zigla at the Malaka'jin, and found him in a quilboar camp, alive but ruined, without the use of an arm and a leg. He drank the draught and asked me not to tell Zankaja the truth. He meant to die in battle rather than live chained to her as an invalid, and he gave me his pendant to take back.\n\nGan'rul cleaned it until it shone, and it brought a succubus to the circle in Neeru's tent, where I subdued her. Gan'rul says he'll carry the news to Zankaja himself, and told me to remember Dogran whenever my new servant starts to sound reasonable, which happens more often than I expected.",
            quests = {
                { id = 1507, name = "Devourer of Souls", npc = "Gan'rul Bloodeye", excludeRace = "Scourge", faction = "Horde", mapID = 1454, x = 0.4820, y = 0.4540, location = "Gan'rul Bloodeye, Orgrimmar" },
                { id = 1508, name = "Blind Cazul", npc = "Cazul", excludeRace = "Scourge", faction = "Horde", mapID = 1454, x = 0.4720, y = 0.4660, location = "Cazul, Orgrimmar" },
                { id = 1509, name = "News of Dogran", npc = "Zankaja", excludeRace = "Scourge", faction = "Horde", mapID = 1454, x = 0.3700, y = 0.5960, location = "Zankaja, Orgrimmar" },
                { id = 1510, name = "News of Dogran", npc = "Gazrog", excludeRace = "Scourge", faction = "Horde", mapID = 1413, x = 0.5180, y = 0.3020, location = "Gazrog, The Barrens" },
                { id = 1511, name = "Ken'zigla's Draught", npc = "Ken'zigla", excludeRace = "Scourge", faction = "Horde", mapID = 1442, x = 0.7320, y = 0.9500, location = "Ken'zigla, Stonetalon Mountains" },
                { id = 1515, name = "Dogran's Captivity", npc = "Grunt Logmar", excludeRace = "Scourge", faction = "Horde", mapID = 1413, x = 0.4460, y = 0.5920, location = "Grunt Logmar, The Barrens" },
                { id = 1512, name = "Love's Gift", npc = "Grunt Dogran", excludeRace = "Scourge", faction = "Horde", mapID = 1413, x = 0.4320, y = 0.4780, location = "Grunt Dogran, The Barrens" },
                { id = 1513, name = "The Binding", npc = "Gan'rul Bloodeye", excludeRace = "Scourge", faction = "Horde", mapID = 1454, x = 0.4820, y = 0.4540, location = "Gan'rul Bloodeye, Orgrimmar" },
            },
        },
        {
            -- Doan Karhan's orb (level 25), pieced together from Blackfathom Deeps and Shadowfang Keep.
            chapter = "The Orb of Soran'ruk",
            requiredLevel = 25,
            summary = "Doan Karhan, who studies the Burning Legion's orbs, waits in the Barrens. He knows of an orb that holds a fallen demon, broken now, its pieces scattered through Blackfathom Deeps and Shadowfang Keep.",
            recap = "When a demon of the Legion falls out of favor, its spirit gets locked in an orb and handed to the Legion's mages and warlocks, and even broken, an orb like that keeps its demon's power. Doan Karhan in the Barrens has spent his life studying them, and he knew where the pieces of one were: Soran'ruk.\n\nThe small fragments were with the acolytes of the Twilight's Hammer in Blackfathom Deeps, and the large one belonged to a wizard in Shadowfang Keep. Neither of them handed theirs over politely. Doan made Soran'ruk whole again and gave it back to me as an orb or a staff, my choice, which is more courtesy than its last owners ever got from me.",
            quests = {
                { id = 1740, name = "The Orb of Soran'ruk", npc = "Doan Karhan", instance = "dungeon", mapID = 1413, x = 0.4920, y = 0.5720, location = "Doan Karhan, The Barrens" },
            },
        },
        {
            -- Zardeth of the Black Claw's brew for Lord Wishock (level 25), under the
            -- Slaughtered Lamb. The last step, the reward from Zggi, is a warlock's alone.
            chapter = "A Noble Brew",
            requiredLevel = 25,
            faction = "Alliance",
            summary = "Zardeth of the Black Claw, in the cellar of the Slaughtered Lamb, has trouble with a nobleman who wants the warlocks of Stormwind investigated. Zardeth has a plan to keep him busy, and it needs a few ingredients.",
            recap = "Lord Wishock had found out about the warlocks under the Slaughtered Lamb and was lobbying the House of Nobles for a full investigation, which Zardeth of the Black Claw took personally. Zardeth's answer was to give the man something else to think about. I fetched a Tear of Tilloa from Stalvan's old garden near Darkshire and a musquash root from the foot of the falls below the Stonewrought Dam, and Zardeth brewed them into a Black Claw stout.\n\nWishock spends his days trying to shut the tavern down and his nights upstairs drinking in it, so he took the stout gladly and tipped me a copper for it. I never found out exactly what it did to him, but the investigation went quiet, and Zardeth's servant Zggi handed me a gift for my trouble, looking as though it hurt to part with it.",
            quests = {
                { id = 335, name = "A Noble Brew", npc = "Zardeth of the Black Claw", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 1453, x = 0.2620, y = 0.7860, location = "Zardeth of the Black Claw, Stormwind" },
                { id = 336, name = "A Noble Brew", npc = "Zardeth of the Black Claw", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 1453, x = 0.2620, y = 0.7860, location = "Zardeth of the Black Claw, Stormwind" },
                { id = 397, name = "You Have Served Us Well", npc = "Zardeth of the Black Claw", race = { "Human", "Gnome" }, faction = "Alliance", mapID = 1453, x = 0.2620, y = 0.7860, location = "Zardeth of the Black Claw, Stormwind" },
            },
        },
        {
            chapter = "Felhunter",
            requiredLevel = 30,
            summary = "Your trainer sends you down to Ratchet to find Strahad Farsan, who knows how to bind a felhunter. A felhunter eats magic. You'll want to be very sure of the binding before you try it.",
            recapAlliance = "A felhunter eats magic. That's the whole appeal. The trouble is you need a book to bind one, and the book was in pieces.\n\nStrahad Farsan down in Ratchet knew the binding, and Krom Stoutarm back in Ironforge knew books, and I spent a good while carrying scraps of moldy paper between the two of them. Eventually Krom had the thing put back together, and Strahad put the Tome of the Cabal in my hands.\n\nI drew the circle, and a felhunter came through starving, and I am, to a felhunter, a walking supper. I got the binding on it before it got a taste.\n\nNow it trots at my heel and sniffs at every mage we pass. I keep my own spellbooks off the floor.",
            recapHorde = "A felhunter takes the Tome of the Cabal, and the Tome of the Cabal, naturally, was in pieces.\n\nStrahad Farsan down in Ratchet knew the binding, and Jorah Annison back in the Undercity knew books, and I carried scraps of moldy paper between the two of them until I knew that road better than some caravans do. Eventually Jorah had the thing put back together, and Strahad handed it over.\n\nI drew the circle, and a felhunter came through hungry. Magic is what they eat, and I'm made of the stuff. I got the binding on it before it got a bite.\n\nNow it walks at my heel and makes mages nervous. I count that in its favor.",
            quests = {
                -- Alliance: Gakin the Darkbinder in Stormwind, then Krom Stoutarm in Ironforge (Wowhead 1798 1758 1802 1804 1795).
                -- On Classic Era and TBC only Gakin gives Seeking Strahad; WoW Forever adds Lago Blackwrench.
                { id = 1798, name = "Seeking Strahad", npc = "Gakin the Darkbinder", faction = "Alliance", mapID = 84, x = 0.2525, y = 0.7856, location = "Gakin the Darkbinder, Stormwind" },
                { id = 1758, name = "Tome of the Cabal", npc = "Strahad Farsan", faction = "Alliance", mapID = 10, x = 0.6263, y = 0.3550, location = "Strahad Farsan, The Barrens" },
                { id = 1802, name = "Tome of the Cabal", npc = "Krom Stoutarm", faction = "Alliance", mapID = 87, x = 0.7419, y = 0.0939, location = "Krom Stoutarm, Ironforge" },
                { id = 1804, name = "Tome of the Cabal", npc = "Krom Stoutarm", faction = "Alliance", mapID = 87, x = 0.7419, y = 0.0939, location = "Krom Stoutarm, Ironforge" },
                -- Horde: Carendin Halgar, then Jorah Annison in the Undercity (3001 1801 1803 1805 1795).
                { id = 3001, name = "Seeking Strahad", npc = "Carendin Halgar", race = "Scourge", faction = "Horde", mapID = 90, x = 0.8506, y = 0.2599, location = "Carendin Halgar, Undercity" },
                { id = 2996, name = "Seeking Strahad", npc = "Gan'rul Bloodeye", excludeRace = "Scourge", faction = "Horde", mapID = 1454, x = 0.4820, y = 0.4540, location = "Gan'rul Bloodeye, Orgrimmar" },
                { id = 1801, name = "Tome of the Cabal", npc = "Strahad Farsan", faction = "Horde", mapID = 10, x = 0.6263, y = 0.3550, location = "Strahad Farsan, The Barrens" },
                { id = 1803, name = "Tome of the Cabal", npc = "Jorah Annison", faction = "Horde", mapID = 90, x = 0.7592, y = 0.3789, location = "Jorah Annison, Undercity" },
                { id = 1805, name = "Tome of the Cabal", npc = "Jorah Annison", faction = "Horde", mapID = 90, x = 0.7592, y = 0.3789, location = "Jorah Annison, Undercity" },
                { id = 1795, name = "The Binding", npc = "Strahad Farsan", mapID = 10, x = 0.6263, y = 0.3550, location = "Strahad Farsan, The Barrens" },
            },
        },
        {
            -- Menara Voidrender's robe (levels 31 to 38). Every city's trainers send
            -- warlocks to her (any one of the four summons counts).
            chapter = "Enchanted Gold Bloodrobe",
            requiredLevel = 31,
            summary = "Your trainer thinks you've earned a reward for your progress, and for not being corrupted yet. Menara Voidrender, staying at Strahad Farsan's tower above Ratchet, makes powerful things for warlocks who work hard. Don't expect any praise from her.",
            recap = "Menara Voidrender doesn't hand out praise, but she does hand out robes to warlocks who earn them, and she made sure I'd earn mine. It started with Robes of the Arcana from a good tailor, since the better the cloth, the more magic it holds. Then a gold bar went to Xizk Goodstitch in Booty Bay to be spun into fine gold thread, and while it was spinning I went to Desolace for vials of Hatefury satyr blood and a lesser infernal stone from the Mannoroc Coven.\n\nAfter that came smoldering coals from the fire elementals near Thoradin's Wall in the Arathi Highlands, the finished thread from Xizk and one of my own soul shards. Menara put it all together into an Enchanted Gold Bloodrobe and told me to wear it with pride. She reminded me that our path comes with corruption, and that as long as my will stays my own I'll do well, and I have no intention of lending it to anyone.",
            quests = {
                { id = 4738, altIds = { 4736, 4737, 4739 }, name = "In Search of Menara Voidrender", npc = "Demisette Cloyce", excludeRace = "Gnome", faction = "Alliance", optional = true, mapID = 1453, x = 0.2540, y = 0.7820, location = "Demisette Cloyce, Stormwind" },
                { id = 4736, altIds = { 4737, 4738, 4739 }, name = "In Search of Menara Voidrender", npc = "Briarthorn", race = "Gnome", faction = "Alliance", optional = true, mapID = 1455, x = 0.5020, y = 0.0540, location = "Briarthorn, Ironforge" },
                { id = 4737, altIds = { 4736, 4738, 4739 }, name = "In Search of Menara Voidrender", npc = "Zevrost", excludeRace = "Scourge", faction = "Horde", optional = true, mapID = 1454, x = 0.4820, y = 0.4540, location = "Zevrost, Orgrimmar" },
                { id = 4739, altIds = { 4736, 4737, 4738 }, name = "In Search of Menara Voidrender", npc = "Kaal Soulreaper", race = "Scourge", faction = "Horde", optional = true, mapID = 1458, x = 0.8600, y = 0.1540, location = "Kaal Soulreaper, Undercity" },
                { id = 1796, name = "Components for the Enchanted Gold Bloodrobe", npc = "Menara Voidrender", mapID = 1413, x = 0.6240, y = 0.3540, location = "Menara Voidrender, The Barrens" },
                { id = 4781, name = "Components for the Enchanted Gold Bloodrobe", npc = "Menara Voidrender", mapID = 1413, x = 0.6240, y = 0.3540, location = "Menara Voidrender, The Barrens" },
                { id = 4782, name = "Components for the Enchanted Gold Bloodrobe", npc = "Xizk Goodstitch", mapID = 1434, x = 0.2860, y = 0.7680, location = "Xizk Goodstitch, Stranglethorn Vale" },
                { id = 4783, name = "Components for the Enchanted Gold Bloodrobe", npc = "Menara Voidrender", mapID = 1413, x = 0.6240, y = 0.3540, location = "Menara Voidrender, The Barrens" },
                { id = 4784, name = "Components for the Enchanted Gold Bloodrobe", npc = "Menara Voidrender", mapID = 1413, x = 0.6240, y = 0.3540, location = "Menara Voidrender, The Barrens" },
                { id = 4786, name = "The Completed Robe", npc = "Menara Voidrender", mapID = 1413, x = 0.6240, y = 0.3540, location = "Menara Voidrender, The Barrens" },
            },
        },
        {
            -- Menara Voidrender's orb (levels 35 to 40), cleansed by Tabetha. The
            -- summons are interchangeable; the felhound and infernal paths are a choice.
            chapter = "The Orb of Orahil",
            requiredLevel = 35,
            summary = "Your trainer says Menara Voidrender above Ratchet can craft an orb that holds a demon to your will. If you're after something more substantial than knowledge, she'll help you make one.",
            recap = "Menara Voidrender makes orbs that hold a demon to a warlock's will, and this time I wanted one of my own. Her acolytes in the tower offered me a choice of demon, a felhound or an infernal, and a gem to capture its spirit with in Desolace. I also needed a summoner's orb from the warlocks of the Mannoroc Coven, which still had a demon of its own inside.\n\nMenara sent me to Tabetha in Dustwallow Marsh to have it cleansed. Tabetha drew the old demon out and left the killing to me, and she was right that it wasn't pretty. I carried the cleansed orb back to Ratchet, and Menara bound the spirit I'd captured into it, as an orb or a staff, whichever I preferred. She keeps asking to hear about my exploits, and I'm happy to oblige, since most of them end well for me.",
            quests = {
                { id = 4968, altIds = { 4965, 4967, 4969 }, name = "Knowledge of the Orb of Orahil", npc = "Demisette Cloyce", excludeRace = "Gnome", faction = "Alliance", optional = true, mapID = 1453, x = 0.2540, y = 0.7820, location = "Demisette Cloyce, Stormwind" },
                { id = 4965, altIds = { 4967, 4968, 4969 }, name = "Knowledge of the Orb of Orahil", npc = "Briarthorn", race = "Gnome", faction = "Alliance", optional = true, mapID = 1455, x = 0.5020, y = 0.0540, location = "Briarthorn, Ironforge" },
                { id = 4967, altIds = { 4965, 4968, 4969 }, name = "Knowledge of the Orb of Orahil", npc = "Zevrost", excludeRace = "Scourge", faction = "Horde", optional = true, mapID = 1454, x = 0.4820, y = 0.4540, location = "Zevrost, Orgrimmar" },
                { id = 4969, altIds = { 4965, 4967, 4968 }, name = "Knowledge of the Orb of Orahil", npc = "Kaal Soulreaper", race = "Scourge", faction = "Horde", optional = true, mapID = 1458, x = 0.8600, y = 0.1540, location = "Kaal Soulreaper, Undercity" },
                { id = 1799, name = "Fragments of the Orb of Orahil", npc = "Menara Voidrender", mapID = 1413, x = 0.6240, y = 0.3540, location = "Menara Voidrender, The Barrens" },
                { id = 4962, name = "Shard of a Felhound", npc = "Acolyte Wytula", optional = true, mapID = 1413, x = 0.6260, y = 0.3520, location = "Acolyte Wytula, The Barrens" },
                { id = 4963, name = "Shard of an Infernal", npc = "Acolyte Magaz", optional = true, mapID = 1413, x = 0.6260, y = 0.3520, location = "Acolyte Magaz, The Barrens" },
                { id = 4961, name = "Cleansing of the Orb of Orahil", npc = "Tabetha", mapID = 1445, x = 0.4600, y = 0.5700, location = "Tabetha, Dustwallow Marsh" },
                { id = 4976, name = "Returning the Cleansed Orb", npc = "Tabetha", mapID = 1445, x = 0.4600, y = 0.5700, location = "Tabetha, Dustwallow Marsh" },
                { id = 4964, name = "The Completed Orb of Dar'Orahil", npc = "Menara Voidrender", optional = true, afterQuest = 4976, mapID = 1413, x = 0.6240, y = 0.3540, location = "Menara Voidrender, The Barrens" },
                { id = 4975, name = "The Completed Orb of Noh'Orahil", npc = "Menara Voidrender", optional = true, afterQuest = 4976, mapID = 1413, x = 0.6240, y = 0.3540, location = "Menara Voidrender, The Barrens" },
            },
        },
        {
            chapter = "Felsteed",
            requiredLevel = 40,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown).
            legacyChallenges = {
                { 62010, 63994 },  -- Experienced Warlock (level 45)
            },
            summary = "Your trainer sends you down to Ratchet, to Strahad Farsan, who knows how a warlock's mount is called. No stable sells one. It comes from somewhere a good deal warmer than Ratchet.",
            recap = "Most people buy a horse. Warlocks get sent to Ratchet.\n\nMy trainer pointed me back down to Strahad Farsan, who by then was practically family, to learn to summon a felsteed. It isn't bought and it isn't bred. You call it, it comes, and it carries you, and it would very much like everybody to know it's from somewhere worse than here.\n\nI've never named mine. It wouldn't answer to it anyway. But it doesn't tire, it doesn't spook, and it has never once wanted a stable or a bucket of oats. The hooves are on fire, mind. Keep it away from anybody's haystack.\n\nA warlock's mount ought to frighten people a little. It saves on conversation.",
            quests = {
                { id = 4488, altIds = { 4487 }, name = "Summon Felsteed", npc = "Demisette Cloyce", faction = "Alliance", mapID = 84, x = 0.2540, y = 0.7820, location = "Demisette Cloyce, Stormwind" },
                { id = 4489, altIds = { 3631 }, name = "Summon Felsteed", npc = "Kaal Soulreaper", faction = "Horde", mapID = 90, x = 0.8621, y = 0.1593, location = "Kaal Soulreaper, Undercity" },
                { id = 4490, name = "Summon Felsteed", npc = "Strahad Farsan", mapID = 10, x = 0.6263, y = 0.3550, location = "Strahad Farsan, Ratchet, The Barrens" },
            },
        },
        {
            -- The infernal (levels 50 to 55): Niby the Almighty and his imp Impsy in Felwood.
            chapter = "Inferno",
            requiredLevel = 50,
            summary = "Niby the Almighty, camped in Felwood with an imp called Impsy, claims he can teach you to call down an infernal. First he wants the core of Kroshius, an infernal that burned out long ago.",
            recap = "Niby the Almighty, who calls himself that without any apparent embarrassment, offered to teach me to call down an infernal, as long as I brought him the core of Kroshius. Kroshius had burned out long ago, so first he had to be lit again, and that was Impsy's department. The imp wanted three flawless fel essences, from the Legashi satyrs of Azshara, the legionnaires of Jaedenar and the felguard sentries of the Blasted Lands, and turned them into fel fire.\n\nI carried it to Shatter Scar Vale and set Kroshius' remains alight. Impsy fully expected him to kill me, and he certainly tried, but I took the infernal core from what was left and brought it to Niby, who scribbled down the secret of the Inferno in a great hurry, being in the middle of his greatest conjuration. Now I can drop a burning demon on anyone who annoys me, which feels like a fair return on the effort.",
            quests = {
                { id = 7601, name = "What Niby Commands", npc = "Niby the Almighty", mapID = 1448, x = 0.4140, y = 0.4480, location = "Niby the Almighty, Felwood" },
                { id = 7602, name = "Flawless Fel Essence", npc = "Impsy", mapID = 1448, x = 0.4140, y = 0.4480, location = "Impsy, Felwood" },
                { id = 7603, name = "Kroshius' Infernal Core", npc = "Impsy", mapID = 1448, x = 0.4140, y = 0.4480, location = "Impsy, Felwood" },
            },
        },
        {
            -- Impsy's Sunken Temple quest (level 52). Any city's warlock trainer passes
            -- on the call (one per starting city shown); Impsy also gives it directly.
            chapter = "Trolls of a Feather",
            requiredLevel = 52,
            summary = "Your trainer has a strange message from Impsy, Niby's imp in Felwood. The imp wants to see you, and asks you to bring a piece of felcloth as a sign of good faith.",
            recap = "Impsy, it turns out, wanted a pet of his own, since it seemed unfair to him that Niby had one and he had nothing, and he wasn't fussy about it being alive. He started with felcloth from the satyrs of Felwood, which he rubbed against his face with alarming affection, then wanted rotting wood from the irontree folk for its eyes and bloodvenom essence from the tainted oozes for that new demon smell.\n\nThe stuffing had to be voodoo feathers, taken from six trolls deep in the Sunken Temple, and Impsy suggested I kill them all, which I did. He stuffed his doll, gave it a demonic hug and paid me with something of Niby's, on the grounds that Niby probably didn't need it, and I saw no reason to ask Niby's opinion.",
            quests = {
                { id = 8419, altIds = { 8420 }, name = "An Imp's Request", npc = "Demisette Cloyce", excludeRace = "Gnome", faction = "Alliance", mapID = 1453, x = 0.2540, y = 0.7820, location = "Demisette Cloyce, Stormwind" },
                { id = 8419, altIds = { 8420 }, name = "An Imp's Request", npc = "Thistleheart", race = "Gnome", faction = "Alliance", mapID = 1455, x = 0.5040, y = 0.0640, location = "Thistleheart, Ironforge" },
                { id = 8419, altIds = { 8420 }, name = "An Imp's Request", npc = "Zevrost", excludeRace = "Scourge", faction = "Horde", mapID = 1454, x = 0.4820, y = 0.4540, location = "Zevrost, Orgrimmar" },
                { id = 8419, altIds = { 8420 }, name = "An Imp's Request", npc = "Kaal Soulreaper", race = "Scourge", faction = "Horde", mapID = 1458, x = 0.8600, y = 0.1540, location = "Kaal Soulreaper, Undercity" },
                { id = 8421, name = "The Wrong Stuff", npc = "Impsy", mapID = 1448, x = 0.4140, y = 0.4480, location = "Impsy, Felwood" },
                { id = 8422, name = "Trolls of a Feather", npc = "Impsy", instance = "dungeon", mapID = 1448, x = 0.4140, y = 0.4480, location = "Impsy, Felwood" },
            },
        },
        {
            -- The Doomguard (level 60): Daio the Decrepit's crystal prison, in the Tainted Scar.
            chapter = "Ritual of Doom",
            requiredLevel = 60,
            summary = "Daio the Decrepit, in the Tainted Scar of the Blasted Lands, knows how to bind a Doomguard. First you'll need a prison strong enough to hold one.",
            recap = "Daio the Decrepit knows the ritual that calls a Doomguard, and also knows what happens when there's nothing ready to hold one. The prison needed binding, which meant the coagulated blood of the Wildspawn satyrs in Dire Maul's Warpwood Quarter, and a casing made from Tears of the Hederine, the anti-magic crystals that the Hederine demons of Darkwhisper Gorge in Winterspring leave behind.\n\nWhen the crystal prison was ready, I went looking for a Doomguard Commander in the Tainted Scar and began the ritual of imprisonment. It fought like something that knew exactly what was being done to it, and it went for me and nobody else, which is why I didn't go alone, and in the end the prison held. Daio gave me the knowledge to conjure and control the beast, though, between us, control is a strong word for what a Doomguard allows.",
            quests = {
                { id = 7581, name = "The Prison's Bindings", npc = "Daio the Decrepit", instance = "dungeon", mapID = 1419, x = 0.3400, y = 0.5020, location = "Daio the Decrepit, Blasted Lands" },
                { id = 7582, name = "The Prison's Casing", npc = "Daio the Decrepit", mapID = 1419, x = 0.3400, y = 0.5020, location = "Daio the Decrepit, Blasted Lands" },
                { id = 7583, name = "Suppression", npc = "Daio the Decrepit", mapID = 1419, x = 0.3400, y = 0.5020, location = "Daio the Decrepit, Blasted Lands" },
            },
        },
        {
            chapter = "Dreadsteed",
            requiredLevel = 60,
            -- WoW Forever's Legacy challenges for the level reached along the way
            -- (each under two IDs; the one Forever lists is shown).
            legacyChallenges = {
                { 62011, 63995 },  -- Master Warlock (level 60)
            },
            summary = "The demon trainer in the city has a name for you: Mor'zul Bloodbringer, out in the Burning Steppes. Mor'zul knows how to call a dreadsteed of Xoroth, and doesn't share that with just anyone.",
            recap = "Anyone can call a felsteed. A dreadsteed of Xoroth you earn, and Mor'zul Bloodbringer in the Burning Steppes made very sure I knew it.\n\nThe shopping list for that ritual would make a dragon weep, partly because thirty-five black dragonscales were on it. But my favorite errand was the imp. Gorzeeki Wildeyes handed me an imp in a jar and had me take it to school. The Scholomance, I mean. It needed their alchemy lab to make a parchment. Only imp I know with an education.\n\nAt the end, in Dire Maul, I set it all out and called. The dreadsteed came through furious. I put it down, and when its spirit rose, I bound it.\n\nIt's still cross about that. We get along fine.",
            quests = {
                { id = 7562, name = "Mor'zul Bloodbringer", npc = "Spackle Thornberry", faction = "Alliance", mapID = 84, x = 0.2566, y = 0.7766, location = "Spackle Thornberry, Stormwind" },
                { id = 7562, name = "Mor'zul Bloodbringer", npc = "Kurgul", faction = "Horde", mapID = 85, x = 0.4752, y = 0.4672, location = "Kurgul, Orgrimmar" },
                { id = 7563, name = "Rage of Blood", npc = "Mor'zul Bloodbringer", mapID = 36, x = 0.1269, y = 0.3164, location = "Mor'zul Bloodbringer, Burning Steppes" },
                { id = 7564, name = "Wildeyes", npc = "Mor'zul Bloodbringer", mapID = 36, x = 0.1269, y = 0.3164, location = "Mor'zul Bloodbringer, Burning Steppes" },
                { id = 7623, name = "Lord Banehollow", npc = "Gorzeeki Wildeyes", mapID = 36, x = 0.1244, y = 0.3163, location = "Gorzeeki Wildeyes, Burning Steppes" },
                { id = 7624, name = "Ulathek the Traitor", npc = "Lord Banehollow", mapID = 77, x = 0.3593, y = 0.4442, location = "Lord Banehollow, Shadow Hold, Felwood" },
                { id = 7625, name = "Xorothian Stardust", npc = "Lord Banehollow", mapID = 77, x = 0.3593, y = 0.4442, location = "Lord Banehollow, Shadow Hold, Felwood" },
                { id = 7626, name = "Bell of Dethmoora", npc = "Mor'zul Bloodbringer", mapID = 36, x = 0.1269, y = 0.3164, location = "Mor'zul Bloodbringer, Burning Steppes" },
                { id = 7627, name = "Wheel of the Black March", npc = "Mor'zul Bloodbringer", mapID = 36, x = 0.1269, y = 0.3164, location = "Mor'zul Bloodbringer, Burning Steppes" },
                { id = 7628, name = "Doomsday Candle", npc = "Mor'zul Bloodbringer", mapID = 36, x = 0.1269, y = 0.3164, location = "Mor'zul Bloodbringer, Burning Steppes" },
                { id = 7629, name = "Imp Delivery", npc = "Gorzeeki Wildeyes", mapID = 36, x = 0.1244, y = 0.3163, location = "Gorzeeki Wildeyes, Burning Steppes" },
                { id = 7630, name = "Arcanite", npc = "Gorzeeki Wildeyes", mapID = 36, x = 0.1244, y = 0.3163, location = "Gorzeeki Wildeyes, Burning Steppes" },
                { id = 7631, name = "Dreadsteed of Xoroth", npc = "Mor'zul Bloodbringer", mapID = 36, x = 0.1269, y = 0.3164, location = "Mor'zul Bloodbringer, Burning Steppes" },
            },
        },
    },
}
