local addonName, SM = ...

-- =============================================================================
-- Classic: Friend of the Timbermaw
-- The one furbolg tribe the fel never took, and what it costs them to stay that
-- way: the Timbermaw quests in Felwood and Winterspring, and Donova Snowden's
-- firewater chain, which finds out what is poisoning the other tribes.
-- =============================================================================

SM.TimbermawData = {
    title = "Friend of the Timbermaw",
    description = "Of all the furbolg tribes in the north of Kalimdor, only the Timbermaw escaped the corruption. Their cousins, the Deadwood of Felwood and the Winterfall of Winterspring, turned savage, and most travelers now strike at any furbolg on sight.\n\nSo the Timbermaw trust almost no one. Earning their trust means fighting their own kin, and finding out what is poisoning them.",
    zone = "Felwood / Winterspring",
    expansion = "Classic",
    recommendedLevel = { min = 48, max = 60 },
    gameVersions = { classicEra = true, tbc = true },
    achievements = {},
    color = { 0.56, 0.40, 0.22 },
    icon = 132183, -- ability_hunter_pet_bear
    portraitDisplayID = 5851, -- Grazle
    adventureCoverTexture = 131848, -- Kalimdor loading screen
    adventureCoverIsLoadingScreen = true,
    -- WoW Forever's Blackmaw Hold: the furbolg dungeon under the Timbermaw's own mountains.
    foreverCover = { texture = 7963784, texCoords = { 0, 1, 0.1592, 0.8408 } },

    startQuest = { id = 8460, name = "Timbermaw Ally", npc = "Grazle", location = "Emerald Sanctuary, Felwood" },
    startMapID = 1448,
    startX = 0.5100,
    startY = 0.8500,

    npcLocations = {
        ["Grazle"] = { mapID = 1448, x = 0.5100, y = 0.8500, location = "Emerald Sanctuary, Felwood" },
        ["Nafien"] = { mapID = 1448, x = 0.6480, y = 0.0820, location = "Timbermaw Hold, Felwood" },
        ["Salfa"] = { mapID = 1452, x = 0.2780, y = 0.3440, location = "Timbermaw Hold, Winterspring" },
        ["Donova Snowden"] = { mapID = 1452, x = 0.3120, y = 0.4520, location = "Frostfire Hot Springs, Winterspring" },
        ["Gorn One Eye"] = { mapID = 1448, x = 0.6520, y = 0.0260, location = "Timbermaw Hold, Felwood" },
        ["Deadwood Cauldron"] = { mapID = 1448, x = 0.6020, y = 0.0590, location = "Felpaw Village, Felwood" },
    },

    npcDisplayIDs = {
        -- Quest givers' models from the cmangos Classic database.
        ["Grazle"] = 5851,
        ["Nafien"] = 5851,
        ["Salfa"] = 6829,
        ["Donova Snowden"] = 8949,
        ["Gorn One Eye"] = 1012,
    },

    chapterDisplayIDs = {
        ["Timbermaw Ally"] = 5851,
        ["The Winterfall"] = 6829,
        ["Firewater"] = 8949,
        ["High Chief Winterfall"] = 9491,
        ["The Root of All Evil"] = 1012,
    },

    chapterIcons = {
        ["Timbermaw Ally"] = 132183,
        ["The Winterfall"] = 135816, -- Winterfall Ritual Totem
        ["Firewater"] = 134865, -- Empty Firewater Flask
        ["High Chief Winterfall"] = 133740, -- Crudely-written Log
        ["The Root of All Evil"] = 135432, -- Demon Summoning Torch
    },

    chapters = {
        {
            -- The feathers and beads the Timbermaw take again and again are left out: they
            -- are reputation turn-ins, not story. A Ritual Totem drops from the corrupted
            -- tribe's furbolgs, and any Timbermaw in the Hold takes it once the player is
            -- Neutral with them.
            chapter = "Timbermaw Ally",
            requiredLevel = 45,
            summary = "Grazle, near the Emerald Sanctuary in southern Felwood, belongs to the only furbolg tribe that escaped the corruption. The Timbermaw trust very few outsiders, because most outsiders attack first. Grazle is willing to let you try.",
            recap = "The Timbermaw are the only furbolgs in Felwood who didn't go mad, and they've paid for it: most travelers can't tell one furbolg from another and swing first. So Grazle, near the Emerald Sanctuary, didn't take my word for anything. He sent me west to fight the Deadwood, his own corrupted kin.\n\nThat earned me a walk north to Nafien, who guards the Felwood door of Timbermaw Hold. Nafien sent me after another Deadwood camp, then asked me to spare him the details. Fighting their own kin weighs on the Timbermaw, even when it has to be done.\n\nTrust comes slowly with them. Nafien let me through the Hold anyway, with a warning: kill no one inside, not even in self-defense.",
            quests = {
                { id = 8460, name = "Timbermaw Ally", npc = "Grazle" },
                { id = 8462, name = "Speak to Nafien", npc = "Grazle", breadcrumbFor = 8461 },
                { id = 8461, name = "Deadwood of the North", npc = "Nafien" },
                { id = 8465, name = "Speak to Salfa", npc = "Nafien", breadcrumbFor = 8464 },
                { id = 8470, name = "Deadwood Ritual Totem", startItem = 20741, optional = true, mapID = 1448, x = 0.4800, y = 0.8900, location = "Felwood", recap = "One of the Deadwood dropped a ritual totem that fairly reeked of despair. I carried it into Timbermaw Hold, and the furbolgs there knew it at once: whatever turned their brethren against them is in it. They meant to study it, and they paid me for the find." },
            },
        },
        {
            chapter = "The Winterfall",
            requiredLevel = 45,
            summary = "On the far side of Timbermaw Hold, Salfa guards the tribe's door into Winterspring. The Winterfall furbolgs out there have turned on the Timbermaw too, and Salfa can't hold them off alone.",
            recap = "Salfa keeps the Winterspring door of Timbermaw Hold and had the same trouble as Nafien, only colder. The Winterfall had gone the way of the Deadwood: angry, afraid, and lashing out at anything they didn't understand, which by now included their cousins.\n\nSalfa asked me to thin their numbers out in Winterfall Village, far to the east, and I did. The thanks came the way the Timbermaw thank everyone, sadly, along with a request to keep at it. They don't have many friends to call on.\n\nI'm starting to see why the Timbermaw keep to themselves. Every errand they give you is a funeral for somebody's cousin.",
            quests = {
                { id = 8464, name = "Winterfall Activity", npc = "Salfa" },
                { id = 8471, name = "Winterfall Ritual Totem", startItem = 20742, optional = true, mapID = 1452, x = 0.6750, y = 0.3600, location = "Winterspring", recap = "A Winterfall had been carrying a ritual totem, twisted into something even the Timbermaw couldn't put a name to. I took it into the Hold anyway. They promised to study it, so that one day the Winterfall might stop raging at them, and I hope they manage it." },
            },
        },
        {
            -- The Empty Firewater Flask drops from Winterfall furbolgs; the Deadwood
            -- Cauldron in Felpaw Village ends Falling to Corruption and starts Mystery Goo.
            chapter = "Firewater",
            requiredLevel = 52,
            summary = "Donova Snowden is camped by the Frostfire Hot Springs in Winterspring to study their strange water, and the Winterfall won't let her near it. The furbolgs guard those springs as if their lives depend on them, and maybe they do.",
            recap = "Donova Snowden came to Winterspring to study the hot springs, and the Winterfall kept chasing her off. After I'd cleared a few of them away, I showed her a flask I'd picked up from one: empty, except for a few drops of something green that almost glowed.\n\nIt reminded her of the sludge in Felwood, so back through the Hold I went, to the Deadwood camp. In it sat a cauldron of the same green muck, and it smelled worse than it looked. Donova suspected something toxic and sent me into the Irontree Woods for droplets from the toxic horrors there, to compare.\n\nThe Deadwood were brewing it, and the Winterfall were drinking it. I couldn't think why anyone would.",
            quests = {
                { id = 5082, name = "Threat of the Winterfall", npc = "Donova Snowden" },
                { id = 5083, name = "Winterfall Firewater", startItem = 12771, mapID = 1452, x = 0.6750, y = 0.3600, location = "Winterspring" },
                { id = 5084, name = "Falling to Corruption", npc = "Donova Snowden" },
                { id = 5085, name = "Mystery Goo", npc = "Deadwood Cauldron", cardItem = 12813 },
                { id = 5086, name = "Toxic Horrors", npc = "Donova Snowden" },
            },
        },
        {
            -- High Chief Winterfall drops the Crudely-written Log. Words of the High Chief
            -- ends with Kelek Skykeeper at the Emerald Sanctuary, and nothing follows it.
            chapter = "High Chief Winterfall",
            requiredLevel = 52,
            summary = "Donova Snowden has worked out what the Winterfall do with the hot springs, and why they guard them. Now she wants their supply cut off, and whoever gives the Winterfall their orders dealt with.",
            recap = "The toxic stuff, Donova worked out, loses its poison when it's mixed with water from the hot springs and keeps only its kick. That's why the Winterfall guarded the springs so fiercely: they needed them to brew their firewater.\n\nSo we cut off the supply. I caught the runners carrying it from Felwood and took their crate, then went to Winterfall Village for the one giving the orders. High Chief Winterfall carried a log, written so crudely that neither Donova nor I could read a word of it.\n\nShe sent me to Kelek Skykeeper of the Emerald Circle, back at the Emerald Sanctuary, who has spent years among the furbolgs of Felwood. He leafed through it and promised to send word once he'd read it all, and I'm still waiting.",
            quests = {
                { id = 5087, name = "Winterfall Runners", npc = "Donova Snowden" },
                { id = 5121, name = "High Chief Winterfall", npc = "Donova Snowden" },
                { id = 5123, name = "The Final Piece", startItem = 12842, mapID = 1452, x = 0.6940, y = 0.3840, location = "Winterfall Village, Winterspring" },
                { id = 5128, name = "Words of the High Chief", npc = "Donova Snowden" },
            },
        },
        {
            -- Both need Exalted with Timbermaw Hold, which the feather and bead turn-ins
            -- earn, so the chapter is optional and the story ends without it. Xandivious
            -- comes when the torch is planted at High Chief Winterfall's cave.
            chapter = "The Root of All Evil",
            requiredLevel = 60,
            summary = "Gorn One Eye, deep inside Timbermaw Hold, has learned something about the Winterfall that the tribe shares with very few outsiders. Become one of the Timbermaw's truest friends, and he will tell you.",
            recap = "The Timbermaw never trust anyone all at once. It took a long time, and more feathers and beads than I care to count, before Gorn One Eye, deep in the Hold, called me a friend of the tribe without pausing first.",
            quests = {
                { id = 8481, name = "The Root of All Evil", npc = "Gorn One Eye", optional = true, requiredRep = { faction = 576, standing = 8 }, recap = "With what I'd brought them, the Timbermaw had worked it out at last: something was ruling the Winterfall from behind. Gorn gave me a torch to plant at the mouth of High Chief Winterfall's cave. A demon named Xandivious came out to see who was knocking, and it took a few friends to put it down.\n\nGorn said the Winterfall's healing could begin now, slowly, and that the fighting would go on anyway. But they had a chance now, which they'd never had before." },
                { id = 8484, name = "The Brokering of Peace", npc = "Gorn One Eye", faction = "Alliance", optional = true, requiredRep = { faction = 576, standing = 8 }, recap = "Then Gorn gave me an offering of peace for King Magni in Ironforge. Magni had once tried to reach the Timbermaw and never heard back, and now their answer came through me. He promised to send diplomats and thanked me for the whole Alliance." },
                { id = 8485, name = "The Brokering of Peace", npc = "Gorn One Eye", faction = "Horde", optional = true, requiredRep = { faction = 576, standing = 8 }, recap = "Then Gorn gave me an offering of peace for Thrall in Orgrimmar. Thrall had once tried to reach the Timbermaw and never heard back, and now their answer came through me. He promised to send diplomats and thanked me for the whole Horde." },
            },
        },
    },
}
