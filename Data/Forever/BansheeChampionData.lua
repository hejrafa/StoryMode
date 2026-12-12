local addonName, SM = ...

-- =============================================================================
-- WoW Forever: The Champion of the Banshee Queen
-- Nathanos Blightcaller at Marris Stead, from both sides: the Horde earns
-- his respect, the Alliance finds out who he is.
-- =============================================================================
--
-- Horde: Lady Sylvanas sends the player to Nathanos (5961). His first three
-- errands (6022, 6042, 6133) are open from the start and stand side by side;
-- all three open Duskwing and The Corpulent One (6135, 6136), and those two
-- open Ramstein (6163). They open The Call to Command (6144) as well, which
-- begins the plot against the Scarlet Crusade: that stays in The Scarlet
-- Crusade's Tyr's Hand, which keeps the errands too on Classic Era and TBC.
-- Alliance: one chain from Highlord Bolvar, The First and the Last (6182) to
-- Order Must Be Restored (6187), a raid quest.
-- Order from Questie's prerequisites for Forever, texts from the client's
-- quest cache and Wowhead's WoW Forever pages. Spots are in the Classic Era
-- frame (see foreverRedrawnMaps in Compatibility.lua).

SM.ForeverBansheeChampionData = {
    title = "The Champion of the Banshee Queen",
    description = "Nathanos Blightcaller was among the first champions of Lady Sylvanas Windrunner. These days he lives on a ruined farm in the Eastern Plaguelands with his hounds, and he doesn't care for visitors.\n\nThe Horde comes to earn his respect. The Alliance comes to find out who he is.",
    descriptionHorde = "Nathanos Blightcaller was among the first champions of Lady Sylvanas Windrunner. These days he lives on a ruined farm in the Eastern Plaguelands with his hounds, and he doesn't care for visitors.\n\nLady Sylvanas thinks you should meet him.",
    descriptionAlliance = "Nathanos Marris was the first human ranger lord, and the last. Stormwind believes he fell defending Lordaeron, somewhere in what is now the Eastern Plaguelands.\n\nSI:7 sent agents to make sure. They found something out there, and it has a name: the Blightcaller.",
    zone = "Eastern Plaguelands",
    expansion = "Classic",
    recommendedLevel = { min = 56, max = 60 },
    requiredLevel = 54,
    gameVersions = { forever = true },
    achievements = {},
    color = { 0.44, 0.30, 0.58 },
    icon = 135492,  -- the Gorewood Bow, one of the rewards at the Alliance's end
    adventureCoverTexture = 7963776,  -- WoW Forever's Eastern Kingdoms loading screen: the Plaguelands have none of their own
    adventureCoverTexCoords = { 0, 1, 0.1592, 0.8408 },  -- the picture, between its transparent bands
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 5961, name = "The Champion of the Banshee Queen", npc = "Lady Sylvanas Windrunner", location = "the Royal Quarter, Undercity", faction = "Horde", gameVersions = { forever = true } },
    startMapID = 1458,
    startX = 0.5780,
    startY = 0.9140,

    npcLocations = {
        ["Lady Sylvanas Windrunner"] = { mapID = 1458, x = 0.5780, y = 0.9140, location = "the Royal Quarter, Undercity" },
        ["Nathanos Blightcaller"] = { mapID = 1423, x = 0.2654, y = 0.7473, location = "Marris Stead, Eastern Plaguelands" },
        ["Highlord Bolvar Fordragon"] = { mapID = 1453, x = 0.7760, y = 0.1860, location = "Stormwind Keep, Stormwind City" },
        ["Master Mathias Shaw"] = { mapID = 1453, x = 0.7580, y = 0.5980, location = "SI:7, Old Town, Stormwind City" },
        ["Flint Shadowmore"] = { mapID = 1422, x = 0.4360, y = 0.8450, location = "Chillwind Camp, Western Plaguelands" },
    },

    npcDisplayIDs = {
        -- Quest givers' models from the cmangos Classic database.
        ["Lady Sylvanas Windrunner"] = 11657,
        ["Nathanos Blightcaller"] = 11814,
        ["Highlord Bolvar Fordragon"] = 5566,
        ["Master Mathias Shaw"] = 1736,
        ["Flint Shadowmore"] = 5908,
    },

    chapters = {
        {
            chapter = "Marris Stead",
            faction = "Horde",
            summary = "Lady Sylvanas Windrunner, in the Undercity's Royal Quarter, wants you to meet her champion. Nathanos Blightcaller keeps to Marris Stead in the Eastern Plaguelands. She thinks you may be ready for him. He'll want proof.",
            recap = "It isn't every day the Dark Lady sends you to meet her champion. Nathanos Blightcaller looked me over and asked if I was there to feed the hounds.\n\nAs it turned out, I was. They eat living rot, which has to be fresh, so I ran through Corin's Crossing collecting it against the clock. Then there were the bats, who had to die because they annoyed him. Every errand came with an insult. After a while I started to think \"imbecile\" was a rank.\n\nOne errand was different. The high elves at Quel'Lithien had a registry with an account of who Nathanos was before he died. He wanted it back, and he wanted them sorry they'd ever had it.\n\nHe told me he trusted I hadn't read it. Not even I would be that idiotic. I'll let you guess.",
            quests = {
                { id = 5961, name = "The Champion of the Banshee Queen", npc = "Lady Sylvanas Windrunner", gameVersions = { forever = true } },
                { id = 6022, name = "To Kill With Purpose", npc = "Nathanos Blightcaller", gameVersions = { forever = true } },
                { id = 6042, name = "Un-Life's Little Annoyances", npc = "Nathanos Blightcaller", parallel = true, gameVersions = { forever = true } },
                { id = 6133, name = "The Ranger Lord's Behest", npc = "Nathanos Blightcaller", parallel = true, gameVersions = { forever = true } },
            },
        },
        {
            chapter = "The Blightcaller's Vengeance",
            faction = "Horde",
            requiredLevel = 56,
            summary = "Nathanos Blightcaller allows that you might be ready for a challenge. He has bigger prey in mind for you, starting with Duskwing, the albino demon bat that hunts north of Marris Stead. For some of it, he says, you should bring friends.",
            recap = "Nathanos Blightcaller said that perhaps I was ready for a challenge. Then he sent me after another bat. This one was white and had a name, which with bats is a bad sign.\n\nAfter Duskwing came a maggot up north that had eaten whole regiments. Nathanos told me it wouldn't trouble him if it ate me too, but he'd prefer that I won. I think that was him being kind.\n\nThen he told me about the farm, the one I'd been standing on all that time. He died there, defending it from the Scourge, and the last thing he saw was Ramstein the Gorger leaning over him. He woke up as one of them, and stayed one until his queen came and set him free.\n\nSo I went into Stratholme and brought him Ramstein's head. He spat, and said it was going on his wall. It's his farm. He can hang what he likes.",
            quests = {
                { id = 6135, name = "Duskwing, Oh How I Hate Thee...", npc = "Nathanos Blightcaller", afterQuest = { 6022, 6042, 6133 }, gameVersions = { forever = true } },
                { id = 6136, name = "The Corpulent One", npc = "Nathanos Blightcaller", parallel = true, afterQuest = { 6022, 6042, 6133 }, gameVersions = { forever = true } },
                { id = 6163, name = "Ramstein", npc = "Nathanos Blightcaller", afterQuest = { 6135, 6136 }, gameVersions = { forever = true } },
            },
        },
        {
            chapter = "The First and the Last",
            faction = "Alliance",
            requiredLevel = 56,
            summary = "Nathanos Marris was the first human ranger lord, and the last. He was lost defending Lordaeron, and nobody ever found a body. Highlord Bolvar Fordragon in Stormwind Keep says SI:7 may have something new.",
            recap = "Nathanos Marris was the only human the high elves ever trained as a ranger lord. He died defending Lordaeron. At least, everyone assumed so. There was never a body, and that should have been the first clue.\n\nSI:7 had put five of its best agents on it. One came back, talked gibberish for three days and died in his sleep. They got two words out of him: \"Nathanos\" and \"Blightcaller.\" So naturally it was my turn.\n\nOnly reconnaissance, Flint Shadowmore told me at Chillwind Camp, and swallowed hard. I went into the Eastern Plaguelands and found three insignias, and nobody left to give them back to. No one has mentioned the fifth agent since.\n\nThen I got close enough to Marris Stead to see the Blightcaller for myself. I knew whose farm that was. The rest took me a moment.",
            quests = {
                { id = 6182, name = "The First and the Last", npc = "Highlord Bolvar Fordragon", gameVersions = { forever = true } },
                { id = 6183, name = "Honor the Dead", npc = "Master Mathias Shaw", gameVersions = { forever = true } },
                { id = 6184, name = "Flint Shadowmore", npc = "Master Mathias Shaw", gameVersions = { forever = true } },
                { id = 6185, name = "The Eastern Plagues", npc = "Flint Shadowmore", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "Order Must Be Restored",
            faction = "Alliance",
            requiredLevel = 56,
            summary = "Somebody has to tell Stormwind what you found at Marris Stead, and Flint Shadowmore at Chillwind Camp is sorry, but it's you. Highlord Bolvar Fordragon is waiting in Stormwind Keep. He won't like it, and he'll want something done.",
            recap = "Telling Highlord Bolvar Fordragon was the worst part, and I'm including the battle. He'd spoken of Nathanos Marris as the best of us. I had to explain that Nathanos was the Blightcaller, that he'd killed SI:7's agents, and that he was champion of the Banshee Queen now. The highlord shouted, and then he just sagged.\n\nThen he told me to gather an army. He meant it, too. So I did, and we marched on a farm. An army against one ranger lord, and it was still closer than I'd have liked.\n\nAfterward the highlord said that wherever Nathanos Marris is now, he's smiling down on me. I'd seen that face up close. It hadn't looked about to start.",
            quests = {
                { id = 6186, name = "The Blightcaller Cometh", npc = "Flint Shadowmore", afterQuest = 6185, gameVersions = { forever = true } },
                { id = 6187, name = "Order Must Be Restored", npc = "Highlord Bolvar Fordragon", gameVersions = { forever = true } },
            },
        },
    },
}
