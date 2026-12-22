local addonName, SM = ...

-- =============================================================================
-- Classic: Captain Sander's Hidden Treasure
-- A dead captain's map, carried by Westfall's murlocs, and four riddles from a
-- wreck on the beach to a chest on an island off the coast. Both factions.
-- =============================================================================
--
-- Chain, from Wowhead's quests and WoW Handbook's guide
-- (wowhandbook.com/news/captain-sanders-hidden-treasure, updated 2026-11-09):
--   Captain Sander's Treasure Map (1357) drops from the murlocs on Westfall's
--   western coast and starts Captain Sander's Hidden Treasure (136, to the
--   Captain's Footlocker) > 138 (to the Broken Barrel by a burned farm's
--   chimney) > 139 (to the Old Jug by the windmill above Jangolode Mine) >
--   140 (to the Locked Chest beside the hut on the northwest island). WoW
--   Forever adds Captain Sander's Locker to the last reward.
--
-- A secret story: only a random drop points the way, so the story stays out
-- of the list until the player holds the map or has one of its quests.

SM.CaptainSanderData = {
    title = "Captain Sander's Hidden Treasure",
    description = "Captain Sander died with a treasure hidden somewhere in Westfall and the map to it in his pocket. The map has since washed up on the coast, where the murlocs found it first.\n\nFollow a dead captain's riddles from a wreck on the beach to a burned farm, a windmill on the cliffs and an island off the coast, and find out what Sander thought worth hiding.",
    zone = "Westfall",
    expansion = "Classic",
    recommendedLevel = { min = 14, max = 18 },
    gameVersions = { classicEra = true, tbc = true },
    revealedBy = { 136, 138, 139, 140 },  -- in the log or done
    revealedByItems = { 1357 },  -- Captain Sander's Treasure Map
    achievements = {},
    color = { 0.62, 0.50, 0.30 },
    icon = "Interface\\Icons\\INV_Misc_Map_01",  -- Captain Sander's Treasure Map
    adventureCoverTexture = 131833,  -- the Deadmines' loading screen, under Westfall
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 136, name = "Captain Sander's Hidden Treasure", location = "the murlocs of Westfall's coast" },
    startMapID = 52,
    startX = 0.2600,
    startY = 0.4780,

    chapterIcons = {
        ["The Treasure Map"] = "Interface\\Icons\\INV_Misc_Map_01",
        ["Sander's Riddles"] = "Interface\\Icons\\INV_Misc_Note_01",
        ["The Locked Chest"] = "Interface\\Icons\\INV_Box_02",
    },

    chapters = {
        {
            chapter = "The Treasure Map",
            summary = "The murlocs on Westfall's western coast sometimes carry a salt-stained map. It belonged to Captain Sander, and its first riddle points to an anchor beside a wreck on the beach.",
            recap = "A murloc on the Westfall coast was carrying a map, which isn't something murlocs usually do. It was Captain Sander's, stained with salt and full of riddles, and the first one pointed to a wreck on the beach with an anchor beside it.\n\nThe captain's footlocker was still there, half buried in the sand, and inside was the next clue.",
            quests = {
                { id = 136, name = "Captain Sander's Hidden Treasure", startItem = 1357, location = "the murlocs of Westfall's coast", mapID = 52, x = 0.2600, y = 0.4780 },
            },
        },
        {
            chapter = "Sander's Riddles",
            summary = "Sander's clues lead inland, to a barrel by the chimney of a burned-out farm, and then north to a jug beside the windmill on the cliffs above Jangolode Mine.",
            recap = "The next clue sent me inland to a farm that had burned down long ago. Nothing was left but a chimney, and a broken barrel beside it with another clue inside.\n\nThat one sent me north, to the windmill on the cliffs above Jangolode Mine and an old jug beside the woodpile. Sander clearly liked to give his riddles one at a time.",
            quests = {
                { id = 138, name = "Captain Sander's Hidden Treasure", location = "Captain's Footlocker, Westfall", mapID = 52, x = 0.2600, y = 0.4780 },
                { id = 139, name = "Captain Sander's Hidden Treasure", location = "Broken Barrel, Westfall", mapID = 52, x = 0.4045, y = 0.4790 },
            },
        },
        {
            chapter = "The Locked Chest",
            summary = "The last clue points out to sea, to the island off Westfall's northwest coast. It's a short swim from the shore below the windmill, and something is waiting beside the hut there.",
            recap = "The last clue pointed out to sea. From the shore below the windmill it was a short swim to the island off the northwest coast, and beside a hut there sat Captain Sander's chest, still locked.\n\nWhatever Sander meant to come back for, I got it instead.",
            quests = {
                { id = 140, name = "Captain Sander's Hidden Treasure", location = "Old Jug, Westfall", mapID = 52, x = 0.4060, y = 0.1710 },
            },
        },
    },
}
