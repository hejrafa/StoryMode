local addonName, SM = ...

-- =============================================================================
-- Classic: Secrets of Uldaman
-- Hammertoe, the Shattered Necklace, the Tablet of Will, and the Platinum Discs.
-- =============================================================================

SM.UldamanData = {
    title = "Secrets of Uldaman",
    description = "The Badlands dig site is more than a ruin full of troggs and Dark Iron dwarves. Uldaman holds titan records, old dwarven fears, and relics that both factions are willing to chase through the dust.\n\nFollow Hammertoe's warning, the Shattered Necklace, and the Platinum Discs to uncover what the Titans left beneath the stone.",
    zone = "Badlands / Ironforge / Orgrimmar / Thunder Bluff / Uldaman",
    zoneByFaction = {
        Alliance = "Badlands / Ironforge / Uldaman",
        Horde = "Badlands / Orgrimmar / Thunder Bluff / Uldaman",
    },
    expansion = "Classic",
    recommendedLevel = { min = 35, max = 47 },
    gameVersions = { classicEra = true, tbc = true },
    achievements = {},
    color = { 0.64, 0.54, 0.34 },
    icon = 134459,
    adventureGuideInstanceName = "Uldaman",
    adventureCoverTexture = 131876, -- Uldaman loading screen
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 720, name = "A Sign of Hope", npc = "Crumpled Map", location = "Hammertoe's Digsite, Badlands", faction = "Alliance" },
    startMapID = 15,
    startX = 0.5300,
    startY = 0.3300,

    npcLocations = {
        ["Crumpled Map"] = { mapID = 15, x = 0.5300, y = 0.3300, location = "Hammertoe's Digsite, Badlands" },
        ["Prospector Ryedol"] = { mapID = 15, x = 0.5300, y = 0.4300, location = "Hammertoe's Digsite, Badlands" },
        ["Hammertoe Grez"] = { mapID = 15, x = 0.3790, y = 0.1060, location = "the outer Uldaman caves, Badlands" },
        ["Magregan Deepshadow"] = { mapID = 15, x = 0.3912, y = 0.1970, location = "the outer Uldaman caves, Badlands" },
        ["Historian Karnik"] = { mapID = 87, x = 0.7700, y = 0.1100, location = "the Hall of Explorers, Ironforge" },
        ["Advisor Belgrum"] = { mapID = 87, x = 0.7700, y = 0.1100, location = "the Hall of Explorers, Ironforge" },
        ["Ambassador Infernus"] = { mapID = 15, x = 0.4150, y = 0.2800, location = "Angor Fortress, Badlands" },
        ["Tablet of Will"] = { mapID = 230, x = 0.2496, y = 0.3461, location = "Galgann Firehammer's chamber, Uldaman" },
        ["Talvash del Kissel"] = { mapID = 87, x = 0.3600, y = 0.0400, location = "the Mystic Ward, Ironforge" },
        ["Dran Droffers"] = { mapID = 85, x = 0.5900, y = 0.3600, location = "Droffers and Son Salvage, Orgrimmar" },
        ["Remains of a Paladin"] = { mapID = 230, x = 0.5326, y = 0.6383, location = "near Revelosh's chamber, Uldaman" },
        ["Jarkal Mossmeld"] = { mapID = 15, x = 0.0200, y = 0.4700, location = "Kargath, Badlands" },
        ["The Discs of Norgannon"] = { mapID = 231, x = 0.5011, y = 0.3313, location = "the treasure chamber beyond Archaedas, Uldaman" },
        ["High Explorer Magellas"] = { mapID = 87, x = 0.6993, y = 0.1855, location = "the Hall of Explorers, Ironforge" },
        ["Dinita Stonemantle"] = { mapID = 87, x = 0.3300, y = 0.6000, location = "the Vault, Ironforge" },
        ["Sage Truthseeker"] = { mapID = 88, x = 0.3400, y = 0.4700, location = "Thunder Bluff" },
        ["Bena Winterhoof"] = { mapID = 88, x = 0.4600, y = 0.3300, location = "Thunder Bluff" },
        ["Prospector Ironband"] = { mapID = 48, x = 0.6580, y = 0.6540, location = "Ironband's Excavation Site, Loch Modan" },
        ["Krom Stoutarm"] = { mapID = 87, x = 0.7420, y = 0.0980, location = "the Hall of Explorers, Ironforge" },
        ["Prospector Stormpike"] = { mapID = 87, x = 0.7380, y = 0.1300, location = "the Hall of Explorers, Ironforge" },
        ["Ghak Healtouch"] = { mapID = 48, x = 0.3700, y = 0.4920, location = "Thelsamar, Loch Modan" },
        ["Patrick Garrett"] = { mapID = 90, x = 0.6240, y = 0.4840, location = "Undercity" },
        ["Theldurin the Lost"] = { mapID = 15, x = 0.5140, y = 0.7640, location = "Badlands" },
        ["Rigglefuzz"] = { mapID = 15, x = 0.4240, y = 0.5240, location = "Badlands" },
        ["Gerrig Bonegrip"] = { mapID = 87, x = 0.5083, y = 0.0562, location = "the Forlorn Cavern, Ironforge" },
        ["Keeper Bel'dugur"] = { mapID = 90, x = 0.5374, y = 0.5446, location = "the Apothecarium, Undercity" },
        ["Nara Wildmane"] = { mapID = 88, x = 0.7565, y = 0.3161, location = "Elder Rise, Thunder Bluff" },
        ["Stone Watcher of Norgannon"] = { mapID = 71, x = 0.3763, y = 0.8140, location = "the gates of Uldum, Tanaris" },
        ["Uldum Pedestal"] = { mapID = 71, x = 0.3763, y = 0.8140, location = "the gates of Uldum, Tanaris" },
    },

    npcDisplayIDs = {
        ["Prospector Ryedol"] = 4900,
        ["Talvash del Kissel"] = 5647,
        ["Dran Droffers"] = 5769,
        -- Quest givers' models from the cmangos Classic database.
        ["Hammertoe Grez"] = 4899,
        ["Historian Karnik"] = 3595,
        ["Advisor Belgrum"] = 3598,
        ["Jarkal Mossmeld"] = 5646,
        ["High Explorer Magellas"] = 3596,
        ["Remains of a Paladin"] = 5711,
        ["Prospector Ironband"] = 3437,
        ["Krom Stoutarm"] = 4988,
        ["Prospector Stormpike"] = 3594,
        ["Baelog"] = 5710,
        ["Ghak Healtouch"] = 1834,
        ["Patrick Garrett"] = 6228,
        ["Theldurin the Lost"] = 4903,
        ["Rigglefuzz"] = 7033,
        ["Gerrig Bonegrip"] = 3599,
        ["Keeper Bel'dugur"] = 5751,
        ["Nara Wildmane"] = 4513,
        ["Stone Watcher of Norgannon"] = 6589,
    },

    chapterDisplayIDs = {
        ["Hammertoe's Warning"] = 1265,
        ["Odd Jobs in the Badlands"] = 7033, -- Rigglefuzz
        ["The Shattered Necklace"] = 1466,
        ["Theldurin's Doom"] = 4903, -- Theldurin the Lost
        ["The Platinum Discs"] = 6589, -- Stone Watcher of Norgannon
    },

    chapterIcons = {
        ["Hammertoe's Warning"] = 134332,
        ["Odd Jobs in the Badlands"] = 133639,  -- inv_misc_bag_10
        ["The Shattered Necklace"] = 133315,
        ["Theldurin's Doom"] = 134455,          -- inv_misc_stonetablet_01, the Tablet of Ryun'eh
        ["The Platinum Discs"] = 134459,
    },

    chapters = {
        {
            chapter = "Hammertoe's Warning",
            faction = "Alliance",
            requiredLevel = 35,
            summary = "There's a crumpled map lying at Hammertoe's Digsite in the Badlands, and the note on it says Hammertoe Grez is alive. Prospector Ryedol, camped just down the road, will want to hear that.",
            recap = "It started with a crumpled map in the Badlands and a note on it saying Hammertoe Grez was alive. Hammertoe was, too, down in Uldaman, and missing an amulet. I got it back.\n\nThen the amulet went on tour: to a prospector in the Badlands, to a historian in Ironforge, to an advisor by way of a note, and back to the historian again. Every leg of it, I should say, walked by me.\n\nAt the end of all that walking, somebody finally handed me a proper job. Kill Ambassador Infernus in Angor Fortress, bring back proof, then go down into Uldaman again for the Tablet of Will before the Shadowforge got to it.\n\nCourier, soldier, treasure hunter. I'd never been all three on one errand before.",
            quests = {
                { id = 720, name = "A Sign of Hope", npc = "Crumpled Map" },
                { id = 721, name = "A Sign of Hope", npc = "Prospector Ryedol" },
                { id = 722, name = "Amulet of Secrets", npc = "Hammertoe Grez" },
                { id = 723, name = "Prospect of Faith", npc = "Hammertoe Grez" },
                { id = 724, name = "Prospect of Faith", npc = "Prospector Ryedol" },
                { id = 725, name = "Passing Word of a Threat", npc = "Historian Karnik" },
                { id = 726, name = "Passing Word of a Threat", npc = "Advisor Belgrum" },
                { id = 762, name = "An Ambassador of Evil", npc = "Historian Karnik" },
                { id = 1139, name = "The Lost Tablets of Will", npc = "Advisor Belgrum" },
            },
        },
        {
            chapter = "Odd Jobs in the Badlands",
            requiredLevel = 35,
            summaryAlliance = "Plenty of people want something out of the Badlands or Uldaman, and few of them want to fetch it themselves. Prospector Ironband has lost a prospector, Krom Stoutarm a treasure, Ghak Healtouch in Thelsamar needs reagents, and a tinkerer called Rigglefuzz is after power stones. None of it is urgent. All of it pays.",
            summaryHorde = "Plenty of people want something out of the Badlands or Uldaman, and few of them want to fetch it themselves. Jarkal Mossmeld in Kargath needs reagents, Patrick Garrett in the Undercity wants the family weapon back, and a tinkerer called Rigglefuzz is after power stones. None of it is urgent. All of it pays.",
            recap = "Between the big jobs, the Badlands kept me busy with small ones. Everybody out there wanted something fetched, found or carried home from Uldaman, and nobody wanted to go down and get it themselves. So I did.",
            quests = {
                -- Errands, none of them needed for the rest of the story. The chapter's
                -- journal entry joins once one of them is done (JournalTab.lua).
                { id = 2418, name = "Power Stones", npc = "Rigglefuzz", optional = true, recap = "Rigglefuzz, a tinkerer in the Badlands, had once shown the Shadowforge dwarves how to use the power stones they dig out of Uldaman, and was thanked by being thrown out. Now Rigglefuzz wanted sixteen of them, to run a robotic rodent forever. The Shadowforge were no better at sharing the second time." },
                { id = 707, name = "Ironband Wants You!", npc = "Prospector Stormpike", faction = "Alliance", optional = true },
                { id = 738, name = "Find Agmond", npc = "Prospector Ironband", faction = "Alliance", optional = true, afterQuest = 707 },
                { id = 739, name = "Murdaloc", npc = "Battered Dwarven Skeleton", faction = "Alliance", optional = true, afterQuest = 738, mapID = 15, x = 0.5090, y = 0.6220, recap = "Prospector Stormpike in Ironforge sent me to Prospector Ironband in Loch Modan, who was worried about a prospector called Agmond, missing out in the Badlands. I found him. He was dead, killed by a trogg called Murdaloc, so I dealt with Murdaloc and twelve of his Stonevault bonesnappers and reported back to Ironband." },
                { id = 704, name = "Agmond's Fate", npc = "Prospector Ironband", faction = "Alliance", optional = true, afterQuest = 739, recap = "Prospector Ironband in Loch Modan had lost a prospector named Agmond, whose last report mentioned carved stone urns at the dig outside Uldaman, and Ironband suspected the urns were what had stirred up the troggs. I brought back four. The troggs did seem to feel strongly about them." },
                -- Uldaman Reagent Run comes after the giver's Badlands Reagent Run.
                { id = 2500, name = "Badlands Reagent Run", npc = "Ghak Healtouch", faction = "Alliance", optional = true, recap = "Ghak Healtouch in Thelsamar sent me into the Badlands with a shopping list: buzzard gizzards, crag coyote fangs and shards from the rock elementals. The buzzards and the coyotes gave theirs up easily enough. The elementals argued the point. Ghak went over every piece, decided I could be trusted with reagents, and had a harder errand ready before I'd sat down." },
                { id = 17, name = "Uldaman Reagent Run", npc = "Ghak Healtouch", faction = "Alliance", optional = true, afterQuest = 2500, recap = "Ghak Healtouch, the alchemist in Thelsamar, wanted a dozen magenta fungus caps from the Uldaman tunnels, with a warning that they puff poison spores when jostled. They do. Ghak paid me with a restorative potion and called the caps an interesting study, yon verily, and I still don't know what yon verily means." },
                { id = 2258, name = "Badlands Reagent Run", npc = "Jarkal Mossmeld", faction = "Horde", optional = true, recap = "Jarkal Mossmeld in Kargath wanted reagents from the Badlands outside the walls: five buzzard gizzards, ten crag coyote fangs and five shards of rock elemental. Out there everything bites, so I collected from whatever bit first. Jarkal counted it all twice and said the ingredient that really mattered was down in Uldaman." },
                { id = 2202, name = "Uldaman Reagent Run", npc = "Jarkal Mossmeld", faction = "Horde", optional = true, afterQuest = 2258, recap = "Jarkal Mossmeld in Kargath wanted a dozen magenta fungus caps out of the Uldaman tunnels, which let off poison spores if you disturb them, so a little care was called for. I took a little care and a lot of poison. Jarkal paid me with a restorative potion, which was exactly the right reward." },
                { id = 2398, name = "The Lost Dwarves", npc = "Prospector Stormpike", faction = "Alliance", optional = true },
                { id = 2240, name = "The Hidden Chamber", npc = "Baelog", faction = "Alliance", optional = true, afterQuest = 2398, recap = "Prospector Stormpike of the Explorers' League sent me after Baelog, whose band had gone into Uldaman and got stuck there. Baelog couldn't go anywhere, but his journal told me how to open a hidden chamber behind a huge locked door, and the chamber was real. Stormpike admitted to having had doubts, which Baelog never had." },
                { id = 1360, name = "Reclaimed Treasures", npc = "Krom Stoutarm", faction = "Alliance", optional = true, recap = "When the troggs overran Uldaman, Krom Stoutarm left his greatest treasure behind in a chest at the end of the North Common Hall. I fought my way to it and carried it home to Ironforge, and it was a beer stein. A Stoutarm without a stein, Krom explained with feeling, is hardly a Stoutarm at all." },
                { id = 2342, name = "Reclaimed Treasures", npc = "Patrick Garrett", faction = "Horde", optional = true, recap = "Patrick Garrett swept the bat pens in the Undercity and felt it was beneath a Garrett. The family weapon was still in their old chest in Uldaman's South Common Hall, from back when the Garretts dug there. I brought it back, and Patrick turned straight to the bats and told them to tremble, which they didn't." },
            },
        },
        {
            chapter = "The Shattered Necklace",
            requiredLevel = 37,
            summaryAlliance = "Somewhere in Uldaman, a shattered necklace is waiting to be found. Broken, but fine work. Track down whoever made it and you might learn what it's worth.",
            summaryHorde = "Dran Droffers, of Droffers and Son Salvage in Orgrimmar, has heard about a valuable necklace somewhere in the Uldaman dig site. Possibly damaged. Droffers doesn't mind damaged, as long as somebody brings it back.",
            recapAlliance = "Somewhere in Uldaman I picked up a shattered necklace. Fine work, badly broken. A thing like that has a maker, so I went looking and found him in Ironforge: Talvash del Kissel. He'd tell me all about it, for five silver bars.\n\nI paid a man to tell me about his own necklace. Moving on.\n\nHis story sent me back into Uldaman, to what was left of a paladin and a journal saying where the gems had gone. Three gems, three corners of the dig, one of them in the fist of the trogg leader, who didn't let go easily. Talvash had given me a Phial of Scrying, so I could report from down there without the walk.\n\nLast, he wanted a power source off the strongest construct in the place. That was Archaedas. Talvash got his necklace back together. I got a story.",
            recapHorde = "Dran Droffers runs a salvage business in Orgrimmar, Droffers and Son, and had heard about a valuable necklace somewhere in the Uldaman dig site. Probably damaged. Droffers didn't mind damaged.\n\nI found it, and it was. No gems. Down in the depths I found what was left of a paladin, and a journal that said where the gems had gone, and I couldn't read a word of it. The nearest translator was Jarkal Mossmeld in Kargath, who'd do it in exchange for borrowing the necklace. Everybody wants a little something.\n\nThree gems and a power source later, the last of them pried off the strongest construct in Uldaman, I'd worn a groove in the road between Kargath and Orgrimmar, and Droffers had the necklace and the gem salvage.\n\nIn that trade, everything's salvage eventually.",
            quests = {
                { id = 2198, name = "The Shattered Necklace", npc = "Shattered Necklace", faction = "Alliance", mapID = 230, x = 0.3900, y = 0.3000, location = "Uldaman" },
                { id = 2199, name = "Lore for a Price", npc = "Talvash del Kissel", faction = "Alliance" },
                { id = 2200, name = "Back to Uldaman", npc = "Talvash del Kissel", faction = "Alliance" },
                { id = 2201, name = "Find the Gems", npc = "Remains of a Paladin", faction = "Alliance" },
                { id = 2204, name = "Restoring the Necklace", npc = "Talvash del Kissel", faction = "Alliance" },
                { id = 2283, name = "Necklace Recovery", npc = "Dran Droffers", faction = "Horde" },
                { id = 2284, name = "Necklace Recovery, Take 2", npc = "Dran Droffers", faction = "Horde" },
                { id = 2318, name = "Translating the Journal", npc = "Remains of a Paladin", faction = "Horde" },
                { id = 2338, name = "Translating the Journal", npc = "Jarkal Mossmeld", faction = "Horde" },
                { id = 2339, name = "Find the Gems and Power Source", npc = "Jarkal Mossmeld", faction = "Horde" },
                { id = 2340, name = "Deliver the Gems", npc = "Jarkal Mossmeld", faction = "Horde" },
                { id = 2341, name = "Necklace Recovery, Take 3", npc = "Dran Droffers", faction = "Horde" },
                { id = 2361, name = "Restoring the Necklace", npc = "Talvash del Kissel", faction = "Alliance", optional = true, afterQuest = 2204, recap = "In the end Talvash del Kissel let me keep the necklace, on two conditions: that I tell everyone, loudly and often, who made it, and that I mention it really isn't cursed. Talvash made it, and it isn't cursed, as far as I know." },
            },
        },
        {
            chapter = "Theldurin's Doom",
            requiredLevel = 35,
            summary = "Out in the Badlands, Theldurin the Lost is sure a doom is coming. He won't say its name in case it hears him, but he knows what he needs to stop it, and it's somewhere down in Uldaman.",
            recap = "Theldurin the Lost, a jumpy dwarf out in the Badlands, was sure a doom was coming and wouldn't say its name in case it heard him. He needed the Tablet of Ryun'eh, from a chest in Uldaman older than anything dwarves ever made. I brought it, and he said it might hold the secret to saving us all, though he still wouldn't say from what.\n\nThe tablet from Uldaman told Theldurin a lot, but not enough. He wanted Yagyin's Digest, a book kept by the very people he'd fled, and he gave me their sigil so they would take me for one of their own.\n\nThey did. Their contact in the city decided I was off to found a new chapter of their order and was glad to help, once I'd brought him three relics he wouldn't say out loud. He wrote them down instead. I brought them.\n\nThe book came with a warning that the truth can burn. Theldurin said they should build me a monument and praise my name until my grandchildren had grandchildren. Then he added that if THEY ever get loose, I can forget the grandchildren. We're all worm food.",
            quests = {
                { id = 709, name = "Solution to Doom", npc = "Theldurin the Lost" },
                { id = 727, name = "To Ironforge for Yagyin's Digest", npc = "Theldurin the Lost", faction = "Alliance" },
                { id = 728, name = "To the Undercity for Yagyin's Digest", npc = "Theldurin the Lost", faction = "Horde" },
                { id = 735, name = "The Star, the Hand and the Heart", npc = "Gerrig Bonegrip", faction = "Alliance" },
                { id = 736, name = "The Star, the Hand and the Heart", npc = "Keeper Bel'dugur", faction = "Horde" },
                { id = 737, name = "Forbidden Knowledge", npc = "Gerrig Bonegrip", faction = "Alliance" },
                { id = 737, name = "Forbidden Knowledge", npc = "Keeper Bel'dugur", faction = "Horde" },
            },
        },
        {
            chapter = "The Platinum Discs",
            requiredLevel = 40,
            summary = "At the very bottom of Uldaman, behind the last of its guardians, a stone watcher keeps the Discs of Norgannon. It has been waiting a very long time for someone to come and ask it questions.",
            recapAlliance = "Past Archaedas, at the very bottom of Uldaman, sits a stone watcher that has been waiting a very long time for someone to ask it a question. I asked. It answered at length. Then I woke the Discs of Norgannon, and they answered at greater length.\n\nThe short of it: the titans shaped the world, and they made the earthen out of stone to look after it. Over the ages the earthen went soft and became something else. You've met the result. They run Ironforge.\n\nI came away with a miniature copy of the discs and took it to the Explorers' League in Ironforge. Proof of where the dwarves came from, small enough to carry under one arm.\n\nMy reward was a voucher for Dinita Stonemantle in the Vault. I found out where a whole people came from and got paid by the bank.",
            recapHorde = "Behind Archaedas, at the bottom of Uldaman, a stone watcher sits waiting for someone with questions. I had a few. It had very old answers, and when it ran out, I woke the Discs of Norgannon for the rest.\n\nHere's the gist. The titans shaped the world and made the earthen out of stone to tend it, and over the ages the earthen softened into flesh. Into dwarves, as it happens. All those dwarves digging up the Badlands were digging up their own family history and didn't know it.\n\nI came away with a miniature copy of the discs and took it to Thunder Bluff, to Sage Truthseeker, who understood exactly what it was.\n\nThen I was handed a voucher for Bena Winterhoof. Secrets of creation, paid out in a slip of paper. I took it. Paper spends.",
            quests = {
                { id = 2278, name = "The Platinum Discs", npc = "The Discs of Norgannon" },
                { id = 2279, name = "The Platinum Discs", npc = "The Discs of Norgannon", faction = "Alliance" },
                { id = 2439, name = "The Platinum Discs", npc = "High Explorer Magellas", faction = "Alliance" },
                { id = 2280, name = "The Platinum Discs", npc = "The Discs of Norgannon", faction = "Horde" },
                { id = 2440, name = "The Platinum Discs", npc = "Sage Truthseeker", faction = "Horde" },
                -- The discs' trail goes on to the sealed gates of Uldum, in Tanaris.
                { id = 2963, name = "Portents of Uldum", npc = "High Explorer Magellas", faction = "Alliance", optional = true, afterQuest = 2439 },
                { id = 2946, name = "Seeing What Happens", npc = "Historian Karnik", faction = "Alliance", optional = true, afterQuest = 2963 },
                { id = 2965, name = "Portents of Uldum", npc = "Sage Truthseeker", faction = "Horde", optional = true, afterQuest = 2440 },
                { id = 2966, name = "Seeing What Happens", npc = "Nara Wildmane", faction = "Horde", optional = true, afterQuest = 2965 },
                { id = 2954, name = "The Stone Watcher", npc = "Stone Watcher of Norgannon", optional = true, afterQuest = { 2946, 2966 } },
                { id = 2977, name = "Return to Ironforge", npc = "Uldum Pedestal", faction = "Alliance", optional = true, afterQuest = 2954 },
                { id = 2964, name = "A Future Task", npc = "Historian Karnik", faction = "Alliance", optional = true, afterQuest = 2977, recap = "The discs from Uldaman had a sequel. Their glyphs mentioned Uldum, a place in the Tanaris desert most people call a myth, and the scholars back home wanted me to carry the discs to its sealed gates and see what happened. Nobody could say what would. They seemed to think that was the exciting part.\n\nAt the gates I touched a pedestal, the discs hummed in my pack, and another stone watcher sprang up, every bit as polite as the first. It was a guardian of entry, it said, and my discs were missing the Plates of Uldum.\n\nNobody knows where the plates are. The scholars put the whole thing on hold and paid me an honorarium. Uldum beckons, they told me. It'll have to keep beckoning." },
                { id = 2967, name = "Return to Thunder Bluff", npc = "Uldum Pedestal", faction = "Horde", optional = true, afterQuest = 2954 },
                { id = 2968, name = "A Future Task", npc = "Nara Wildmane", faction = "Horde", optional = true, afterQuest = 2967, recap = "The discs from Uldaman had a sequel. Their glyphs mentioned Uldum, a place in the Tanaris desert most people call a myth, and the scholars back home wanted me to carry the discs to its sealed gates and see what happened. Nobody could say what would. They seemed to think that was the exciting part.\n\nAt the gates I touched a pedestal, the discs hummed in my pack, and another stone watcher sprang up, every bit as polite as the first. It was a guardian of entry, it said, and my discs were missing the Plates of Uldum.\n\nNobody knows where the plates are. The scholars put the whole thing on hold and paid me an honorarium. Uldum beckons, they told me. It'll have to keep beckoning." },
            },
        },
    },
}
