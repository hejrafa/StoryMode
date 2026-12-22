local addonName, SM = ...

-- =============================================================================
-- WoW Forever: The Dying God
-- A dying Wild God, a corrupted branch of Nordrassil and the druid who stole a god's power.
-- It ends in two raids: Hyjal Summit, with the Wild King, and the Barrow
-- Deeps, the night elves' prisons beneath the mountain.
-- =============================================================================

SM.ForeverMountHyjalData = {
    title = "The Dying God",
    description = "Years after Archimonde fell, Mount Hyjal is still scarred. Fel ash poisons its slopes, warlocks pick through the ruins of the war, and the Wild Gods who watch over the mountain have begun to falter.\n\nWhen a dying god presses a corrupted branch of the World Tree into your hands, a hermit druid, a meddling crow and the wild spirits of the mountain all have questions about it, and none of them are simple.",
    zone = "Mount Hyjal / Moonglade",
    expansion = "Classic",
    recommendedLevel = { min = 55, max = 60 },
    requiredLevel = 55,
    gameVersions = { forever = true },
    achievements = {},
    color = { 0.38, 0.60, 0.36 },
    icon = "Interface\\Icons\\Spell_Nature_Tranquility",
    adventureCoverTexture = 7963778,  -- Hyjal Summit's loading screen: Nordrassil above the summit
    adventureCoverTexCoords = { 0, 1, 0.1592, 0.8408 },  -- the picture, between its transparent bands
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 91952, name = "The Source of the Corruption", npc = "Greta Mosshoof", location = "Emerald Sanctuary, Felwood" },
    startMapID = 1448, startX = 0.5120, startY = 0.8220,

    npcLocations = {
        ["Greta Mosshoof"] = { mapID = 1448, x = 0.5120, y = 0.8220, location = "Emerald Sanctuary, Felwood" },
        ["Ketharas"] = { mapID = 2482, x = 0.7320, y = 0.8180, location = "the hermit's cave, Mount Hyjal" },
        ["Hyacinth"] = { mapID = 2482, x = 0.5400, y = 0.8420, location = "the ancients' outpost, Mount Hyjal" },
        ["Fraxinus"] = { mapID = 2482, x = 0.5360, y = 0.8440, location = "the ancients' outpost, Mount Hyjal" },
        ["Curious Crow"] = { mapID = 2482, x = 0.4820, y = 0.8580, location = "the road below the Felblood Scar, Mount Hyjal" },
        ["Felflick"] = { mapID = 2482, x = 0.4940, y = 0.7720, location = "the entrance to the Felblood Scar, Mount Hyjal" },
        ["Velician"] = { mapID = 2482, x = 0.3660, y = 0.7820, location = "west of the Felblood Scar, Mount Hyjal" },
        ["Dendrite Starblaze"] = { mapID = 1450, x = 0.5620, y = 0.3040, location = "Nighthaven, Moonglade" },
        ["Orokai"] = { mapID = 1450, x = 0.4100, y = 0.4360, location = "southwest of Nighthaven, Moonglade" },
        ["Jereman"] = { mapID = 2482, x = 0.4160, y = 0.4560, location = "Cradle of Tranquility, Mount Hyjal" },
        ["Renalard"] = { mapID = 2482, x = 0.6000, y = 0.4920, location = "Dae'gun, Mount Hyjal" },
        ["Marrosis"] = { mapID = 2482, x = 0.2700, y = 0.5020, location = "Mourning's Rest, Mount Hyjal" },
        ["Skylord Omnuron"] = { mapID = 2482, x = 0.5420, y = 0.6380, location = "Shrine of Aviana, Mount Hyjal" },
        ["Tiala Whitemane"] = { mapID = 2482, x = 0.6880, y = 0.5040, location = "Summit of Eternity, Mount Hyjal" },
        ["Thera Duskwhisper"] = { mapID = 1452, x = 0.5280, y = 0.4040, location = "outside the Barrow Deeps, Winterspring" },
        ["Nelanna Keeneye"] = { mapID = 1452, x = 0.5280, y = 0.4040, location = "outside the Barrow Deeps, Winterspring" },
        ["Maerion Thaelemaches"] = { mapID = 2482, x = 0.5340, y = 0.3340, location = "Dae'gun, Mount Hyjal" },
    },

    npcDisplayIDs = {
        -- Quest givers' models from the cmangos Classic database.
        ["Dendrite Starblaze"] = 11769,
        -- Quest givers' models from Wowhead's WoW Forever data.
        ["Ketharas"] = 139519,
        ["Hyacinth"] = 2722,
        ["Fraxinus"] = 131608,
        ["Curious Crow"] = 140365,
        ["Felflick"] = 143840,
        ["Velician"] = 146374,
        ["Orokai"] = 1460,
        ["Jereman"] = 142089,
        ["Renalard"] = 141717,
        ["Marrosis"] = 144961,
        ["Skylord Omnuron"] = 32245,
        ["Tiala Whitemane"] = 32086,
        ["Thera Duskwhisper"] = 145525,
        ["Nelanna Keeneye"] = 144275,
        ["Maerion Thaelemaches"] = 144963,
        ["Lorekeeper Lydros"] = 14407,
    },

    chapters = {
        {
            chapter = "The Hermit of the Foothills",
            summary = "Fel taint keeps washing down off Mount Hyjal into Felwood, and Greta Mosshoof at the Emerald Sanctuary wants to know where it starts. Up on the mountain's lower slopes lives a hermit druid called Ketharas. Start with him.",
            recap = "Up on the lower slopes of Hyjal lives a hermit druid called Ketharas, in a cave, by choice. I liked him right away. Anyone who picks a cave over company has given it some thought.\n\nHe eased me in with seeds and owl eggs, then sent me west to the ancients and dryads still nursing their wounds from the war. That's where it got hard. One of their own, an ancient named Sunderbark, was too far gone in the corruption to come back, and somebody had to put him down.\n\nI did. Then I planted a seed in what was left of him.\n\nAfter that they sent me looking for a bird. A small one, I was told, with a great deal of power.",
            quests = {
                { id = 91952, name = "The Source of the Corruption", npc = "Greta Mosshoof", gameVersions = { forever = true } },
                { id = 95568, name = "Seeds for a New Season", npc = "Ketharas", gameVersions = { forever = true } },
                { id = 95569, name = "Hope for Hatchlings", npc = "Ketharas", gameVersions = { forever = true } },
                -- Ketharas's errands: the seeds open Violence Into Verdure, the seeds and
                -- eggs open The Bounty of Nature, and Ancient Allies needs them all.
                { id = 93747, name = "Violence Into Verdure", npc = "Ketharas", parallel = true, gameVersions = { forever = true }, afterQuest = 95568 },
                { id = 93759, name = "The Bounty of Nature", npc = "Ketharas", parallel = true, gameVersions = { forever = true }, afterQuest = { 95568, 95569 } },
                { id = 95611, name = "Rites of Respect", npc = "Ketharas", parallel = true, gameVersions = { forever = true }, afterQuest = 93759 },
                { id = 90487, name = "Ancient Allies", npc = "Ketharas", gameVersions = { forever = true }, afterQuest = { 93747, 95611 } },
                { id = 91754, name = "Rub Some Dirt In It", npc = "Hyacinth", gameVersions = { forever = true } },
                { id = 91755, name = "Leaves to Ligatures", npc = "Hyacinth", parallel = true, gameVersions = { forever = true }, afterQuest = 90487 },
                { id = 91770, name = "Bark Bite", npc = "Hyacinth", gameVersions = { forever = true }, afterQuest = { 91754, 91755 } },
                { id = 92959, name = "The Dying Ancients", npc = "Fraxinus", gameVersions = { forever = true } },
                { id = 95766, name = "Fine Feathered Friend", npc = "Fraxinus", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "The Curious Crow",
            summary = "The bird the ancients sent you after is a crow, perched by the road below the Felblood Scar. It has strong opinions about the Ashen Reign, the warlocks working fel ash nearby. It also has a plan, and the plan starts with pinecones.",
            recap = "The bird was a crow, and the crow was trouble, the good kind. A warlock outfit was cooking things up out of fel ash below the Felblood Scar, and she wanted it stopped. Her plan started with pinecones.\n\nPrickly ones. Turns out a prickly pinecone, delivered with feeling, ruins a warlock's workstation. I ruined four.\n\nThen she got bold. The warlocks kept a demon in a cage, Felflick, and she dangled an iron key where Felflick could see it. For a shot at freedom, Felflick told me whose bones to fetch and whose soulstone to take. The bones went onto the warlocks' own heap, and something big and foul crawled back out. I put it back down.\n\nAfter all that, Felflick wanted paying. What I did about that stays between me and the crow.",
            quests = {
                { id = 95317, name = "Notation, Notation, Notation", npc = "Curious Crow", gameVersions = { forever = true } },
                { id = 96262, name = "Prickly Pinecones", npc = "Curious Crow", gameVersions = { forever = true } },
                { id = 95380, name = "A Prolific Source", npc = "Curious Crow", gameVersions = { forever = true } },
                { id = 95316, name = "The Experimental Method", npc = "Curious Crow", gameVersions = { forever = true } },
                { id = 95320, name = "A Curious Question", npc = "Curious Crow", gameVersions = { forever = true } },
                { id = 95318, name = "Taste of Ash", npc = "Felflick", gameVersions = { forever = true } },
                { id = 95319, name = "Crystalline Collection", npc = "Felflick", gameVersions = { forever = true } },
                { id = 95378, name = "The Hydra's Head", npc = "Felflick", gameVersions = { forever = true } },
                { id = 95379, name = "A Revenge So Sweet", npc = "Felflick", gameVersions = { forever = true } },
                { id = 96435, name = "A Fitting End", npc = "Felflick", gameVersions = { forever = true } },
                { id = 96255, name = "Amalgamated Marrow", location = "the bone pile west of the Felblood Scar, Mount Hyjal", mapID = 2482, x = 0.4070, y = 0.8020, gameVersions = { forever = true } },
                { id = 96322, name = "A Revenge Now Bitter", npc = "Felflick", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "A Branch of the World Tree",
            summary = "West of the Felblood Scar, out in the ash, a Wild God named Velician lies dying, with a faintly glowing branch close at hand. Velician has one last errand, and you're the only one near enough to hear it.",
            recap = "In the ash west of the warlock camp I found a Wild God dying. Velician. You don't forget a thing like that. Velician pressed a branch of the World Tree into my hands, gone bad, with a sickly green crystal grown out of it, and begged that it reach the crow.\n\nNobody on the mountain could read it, so it went down to Moonglade, to an ancient called Orokai. Orokai sat with the branch a while and then showed me what it remembered. A druid named Ve'han Talongrasp had stolen part of a Wild God's power. And he'd talked about a Pact.\n\nNobody ever forms a Pact to plant flowers.\n\nI carried that back up the mountain.",
            quests = {
                { id = 96321, name = "The Dying God", npc = "Velician", gameVersions = { forever = true } },
                { id = 96131, name = "An Oldstone But An Old Friend", npc = "Curious Crow", gameVersions = { forever = true } },
                { id = 92612, name = "Aid from Moonglade", npc = "Ketharas", gameVersions = { forever = true } },
                { id = 96209, name = "The Ancient, Orokai", npc = "Dendrite Starblaze", gameVersions = { forever = true } },
                { id = 95006, name = "Stolen Power", npc = "Orokai", gameVersions = { forever = true } },
                { id = 93773, name = "The Pact", npc = "Dendrite Starblaze", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "Gifts of the Wild Gods",
            summary = "Ketharas has an idea for turning Ve'han Talongrasp's stolen power back on him, but a hermit's magic won't stretch that far. It will take gifts from the Wild Gods themselves. Ketharas sends you back to the crow, who knows how to ask.",
            recap = "Ketharas had a plan to turn the stolen power back on the thief, and it needed gifts from the gods themselves. So I went shopping among the Wild Gods.\n\nThere's an effigy on a bridge above the Cradle of Tranquility. Touch it and Jereman comes, cleverest of the lot, they say, and Jereman knew exactly who to ask. A fox in the ruins of Dae'gun said the spell could feed on the ashes of Azgalor, one of the Legion's lieutenants, so I took a pinch of a demon lord. Another god wanted a drop of the life the Scourge had stolen, so I took that back off the Scourge. And a jewel from the harpies' nests. The harpies were not consulted.\n\nI came away with a much higher opinion of foxes.",
            quests = {
                { id = 96930, name = "The Capricious Corvid", npc = "Ketharas", gameVersions = { forever = true }, afterQuest = 93773 },
                { id = 96931, name = "Heading Up the Mountain", npc = "Curious Crow", gameVersions = { forever = true } },
                { id = 96964, name = "A Clever Creature", npc = "Jereman", gameVersions = { forever = true } },
                { id = 92335, name = "Ashes of the Legion Ascent", npc = "Renalard", gameVersions = { forever = true } },
                { id = 96939, name = "The Balance of Life and Death", npc = "Jereman", gameVersions = { forever = true } },
                { id = 92317, name = "Stolen Life", npc = "Marrosis", gameVersions = { forever = true } },
                { id = 92171, name = "Taking to New Heights", npc = "Ketharas", gameVersions = { forever = true } },
                { id = 92500, name = "A Bit of the Sky", npc = "Skylord Omnuron", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "Ve'han's Fall",
            summary = "Ketharas has bound the Wild Gods' gifts into the branch and made something new of it: the Staff of the Mountain. Carry it up to Tiala Whitemane at the Summit of Eternity. Ve'han Talongrasp has had his stolen power long enough.",
            recap = "Ketharas bound the gods' gifts into the branch, and out came the Staff of the Mountain. Up at the Summit of Eternity the druids put a name to the enemy: the Blackthorne Pact. Druids who'd lost their immortality, blamed Malfurion for it, and swore they'd take that power back.\n\nThe staff did what it was made for. Point it at one of them and the wards came off, and then it was a plain fight, which suited me. Ve'han's wards came off too, in the lodge under the great tree, and without his stolen power he went down like anybody else.\n\nThe Wild God he'd been trying to devour turned out to be Jereman, cleverest of the lot. She went home free, and I didn't bring up the cleverest part. The druids thanked me, and offered the hermit a standing welcome, should Ketharas ever want company.\n\nI wouldn't hold my breath.",
            quests = {
                { id = 90647, name = "The Staff of the Mountain", npc = "Ketharas", gameVersions = { forever = true }, afterQuest = { 92317, 92335, 92500 } },
                { id = 92169, name = "Paying Back the Pact", npc = "Tiala Whitemane", gameVersions = { forever = true } },
                { id = 92833, name = "Ve'han's Fall", npc = "Tiala Whitemane", gameVersions = { forever = true } },
                { id = 93521, name = "Challenger of the Gods", location = "Nordrassil Lodge, Mount Hyjal", mapID = 2482, x = 0.7690, y = 0.3540, gameVersions = { forever = true } },
                { id = 99670, name = "Return to Jereman", npc = "Tiala Whitemane", gameVersions = { forever = true } },
                { id = 93848, name = "Work Well Done", npc = "Tiala Whitemane", gameVersions = { forever = true } },
            },
        },
        -- The Gods of the Summit series, inside the Hyjal Summit raid (20
        -- players, open since December 9, 2026; the entrance is at the top of
        -- the mountain near Nordrassil, 89.0 32.0). Jereman (a second NPC, with
        -- the same model) gives each step inside the raid. Wowhead lists no
        -- quest before The Gods of the Summit, so the chapter waits for nothing
        -- but level 60.
        {
            chapter = "The Wild King",
            -- WoW Forever's Legacy challenge for the raid, Conqueror of the Wilds
            -- ("Defeat the following encounters in Hyjal Summit."). Forever has it
            -- under two IDs; the one it lists is shown.
            legacyChallenge = { 62034, 64019 },
            requiredLevel = 60,
            summary = "Jereman is free, and worried. The other Wild Gods at Hyjal's summit have gone silent, and Ve'han's notes name the master he served: the Wild King. Gather a raid and meet her inside Hyjal Summit, near Nordrassil at the top of the mountain.",
            recap = "Ve'han had only ever been a disciple. His notes named his master, the Wild King, who'd struck a bargain with the Ashen Reign's warlocks to trap the Wild Gods and drain them dry. The gods up at the summit had gone quiet, and Jereman meant to find out why.\n\nSo up we went, a whole raid of us with a Wild God for a guide, through a great many of the Blackthorne Pact and then down again, into the Rootspire below the mountain, where something very old was in pain. It made her feathers crawl. I don't have any feathers, and my skin crawled anyway.\n\nAt the end of it waited Valdrus Blackthorne, the Wild King himself. Jereman stayed behind to guard Nythus the Dreambound, and sent us on. Only blood could repay what Blackthorne had done, she said.\n\nWe saw to it. The gods of the summit are free of him, and somewhere down the mountain a hermit is probably pretending not to be pleased.",
            quests = {
                { id = 93314, name = "The Gods of the Summit", npc = "Jereman", location = "inside Hyjal Summit, Mount Hyjal", mapID = 2482, x = 0.8900, y = 0.3200, instance = "raid", gameVersions = { forever = true } },
                { id = 99600, name = "The Darkness Below", npc = "Jereman", location = "inside Hyjal Summit, Mount Hyjal", mapID = 2482, x = 0.8900, y = 0.3200, instance = "raid", gameVersions = { forever = true } },
                { id = 99602, name = "The Wild King Must Die", npc = "Jereman", location = "inside Hyjal Summit, Mount Hyjal", mapID = 2482, x = 0.8900, y = 0.3200, instance = "raid", gameVersions = { forever = true } },
            },
        },
        -- The Barrow Deeps, the Watchers' prisons under Mount Hyjal (10 players,
        -- open since December 9, 2026). Its entrances are in Mount Hyjal (70.0
        -- 62.0), Winterspring (52.8 40.4, where the Watchers stand) and Blackmaw
        -- Hold. The first five bosses drop the shards of the Corrupted Gemstone,
        -- which starts Secret of the Barrow Deeps; the second step needs an
        -- Intricate Filigree from Nelanna Keeneye (Honored with the Watchers) and
        -- makes the key to the sealed back of the raid. Wowhead calls that step
        -- Alliance only, but Thera serves both factions and has no Horde
        -- version, so the chapter shows it to both. Texts from Wowhead and the
        -- client's quest cache; the raid was days old when this was written.
        {
            chapter = "The Barrow Deeps",
            -- WoW Forever's Legacy challenge for the raid, Conqueror of the Deeps
            -- ("Defeat the following encounters in the Barrow Deeps."). Forever has
            -- it under two IDs; the one it lists is shown.
            legacyChallenge = { 62035, 64020 },
            requiredLevel = 60,
            summary = "Under Mount Hyjal lie the Barrow Deeps, the prisons of the night elves, and something down there has locked out the very jailers who guard them. Thera Duskwhisper of the Watchers keeps vigil at the Winterspring entrance. Gather a raid and go where she can't.",
            recap = "Under Mount Hyjal lies a maze of night elf prisons called the Barrow Deeps, kept by the Watchers. Lately the Watchers couldn't get in. Something had turned their own wards against them.\n\nSo we went down without them. Five of the things we fought down there carried shards of the same corrupted gem. I fitted them together and showed Thera Duskwhisper, and she recoiled as if I'd handed her something rotten. It showed how far her sisters had fallen, she said. It might also be how she rooted them out.\n\nThat meant a key, made from the gem with arcanite, an eternal essence and a filigree that Nelanna Keeneye sells only to friends of the Watchers, which took me a while to become. Thera forged it. The sealed door at the back of the Deeps is open to us now, and I'm told that counts as good news.",
            quests = {
                { id = 97267, name = "Unsullied Owl Statuette", startItem = 275985, location = "inside the Barrow Deeps, Winterspring", mapID = 1452, x = 0.5280, y = 0.4040, instance = "raid", optional = true, gameVersions = { forever = true }, recap = "Down in the Deeps I found a stone owl with sapphires for eyes, still humming with a little magic. The Watchers would want it, so I brought it to Thera Duskwhisper. Honestly, I was glad to stop being stared at." },
                { id = 96265, name = "Secret of the Barrow Deeps", startItem = 277154, location = "inside the Barrow Deeps, Winterspring", mapID = 1452, x = 0.5280, y = 0.4040, instance = "raid", gameVersions = { forever = true } },
                { id = 97235, name = "A Ring of Gems", npc = "Nelanna Keeneye", optional = true, gameVersions = { forever = true }, recap = "Nelanna Keeneye, the Watchers' quartermaster, was making rings for their ranks and had the gems but not the metal. I brought her eight enchanted thorium bars and got first pick of the rings. From a quartermaster, that's practically a hug." },
                { id = 96266, name = "Secret of the Barrow Deeps", npc = "Thera Duskwhisper", gameVersions = { forever = true } },
            },
        },
        -- Quel'Shalla, the Perfect Darkness: a secret chapter, found on
        -- 2026-12-18. Sonya Darkhallow, behind the Deeps' sealed door,
        -- sometimes drops Sonya's Darkened Glaive (269027). With it equipped,
        -- Maerion Thaelemaches in Mount Hyjal has more to say and sends the
        -- player to Lorekeeper Lydros in Dire Maul. The Darkened Glaive is four
        -- quests, none with a giver on Wowhead: 97269 (Lydros studies the
        -- glaive, read here as Maerion's, who sends the player), 96769 (back to
        -- Maerion), 97272 (his plan) and 97273, fought with the glaive against
        -- Umbrinoth, the hidden boss behind Sonya, who shows the way once she is
        -- resurrected after her fight. Its reward, Quel'Shalla (276786), can
        -- take Quel'Serrar's place at the end of the Dawn Waker. The chapter
        -- stays hidden until the character has held the glaive or taken one of
        -- the quests. Steps follow Wowhead's walkthrough by the WoW Secret
        -- Finding Discord (wowhead.com/forever/guide=35471, updated 2026-12-18).
        {
            chapter = "The Perfect Darkness",
            gameVersions = { forever = true },
            requiredLevel = 60,
            revealedBy = { 97269, 96769, 97272, 97273 },
            revealedByItems = { 269027, 276786 },
            summary = "Sonya Darkhallow, behind the sealed door of the Barrow Deeps, sometimes leaves a darkened glaive behind. Wield it, and Maerion Thaelemaches in Mount Hyjal will want a word. The glaive was made for someone once, and whatever spoiled it is still down there.",
            recap = "Sonya Darkhallow left a glaive behind, as dark as the Deeps it came from. I didn't know what I had until Maerion Thaelemaches saw it in my hand. He knew a scholar who might, and sent me to Lorekeeper Lydros in Dire Maul.\n\nLydros studied it and heard a name in its magic: Quel'Shalla. It was made for a sentinel or a warden, he thought, and something had corrupted it since. Maerion knew what that meant. The demon responsible was still in the Barrow Deeps.\n\nSo we went back down. Sonya had to be raised from the dead before she would show us the way, and behind her waited Umbrinoth. I fought with the glaive in hand, and every minion it cut down fed it, until it was strong enough to finish him. When it was over, the glaive had its name back: Quel'Shalla, the Perfect Darkness.",
            quests = {
                { item = 269027, name = "Sonya's Darkened Glaive", location = "inside the Barrow Deeps, Winterspring", mapID = 1452, x = 0.5280, y = 0.4040, instance = "raid", objective = "Defeat Sonya Darkhallow behind the sealed door of the Barrow Deeps and loot Sonya's Darkened Glaive. It doesn't drop every time. Then equip it and speak with Maerion Thaelemaches in Mount Hyjal.", gameVersions = { forever = true } },
                { id = 97269, name = "The Darkened Glaive", npc = "Maerion Thaelemaches", gameVersions = { forever = true } },
                { id = 96769, name = "The Darkened Glaive", npc = "Lorekeeper Lydros", instance = "dungeon", location = "Dire Maul, Feralas", gameVersions = { forever = true } },
                { id = 97272, name = "The Darkened Glaive", npc = "Maerion Thaelemaches", gameVersions = { forever = true } },
                { id = 97273, name = "The Darkened Glaive", npc = "Maerion Thaelemaches", instance = "raid", objective = "Resurrect Sonya Darkhallow after her fight in the Barrow Deeps to open the way to Umbrinoth. Fight him and his minions with Sonya's Darkened Glaive equipped until it has absorbed enough demonic energy, then destroy him.", gameVersions = { forever = true } },
            },
        },
    },
}
