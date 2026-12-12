local addonName, SM = ...

-- =============================================================================
-- WoW Forever: The Fallen Skyborne
-- Two Skyborne dead on the bank of the Thondroril River, remains below the
-- falls at its source, and a trail through the Argent Dawn's camps to the road
-- to Quel'Thalas. Both factions, level 53 and up; the last step goes to the
-- High Order in Stormwind for the Alliance, to the Windshapers in Orgrimmar
-- for the Horde. Forever's own chain since 1.60.1.
-- =============================================================================
--
-- Chain, from Wowhead's WoW Forever quest and NPC pages (2026-12-11):
--   River Ends (7790): the Fallen Skyborne on the Thondroril River, just north
--   of the bridge (Eastern Plaguelands 8.0 55.4, Western Plaguelands 70.0
--   44.2; not up on every layer), to the Argent Wayfinder, an object at the
--   river's source below the falls (4.0 33.0, west of Terrorweb Tunnel). A
--   level 56 Plague Eater turns up as it completes > Rapid Escape (8152, the
--   Argent Wayfinder) to the Argent Medic at Light's Hope Chapel > Argent
--   Arbiter (97986) to the Argent Medic at the field camp northwest of
--   Blackwood Lake (40.4 35.2) > Bleeding Edge (98109) to Adon, northwest of
--   Northdale > Stormwind's High Order (97987, Alliance: Saera Wirraway in the
--   Park, or in the Keep, where she stands as well) or Orgrimmar's Windshapers
--   (97988, Horde: Corswyn Aseril in the Valley of Wisdom). Neither believes
--   a word of it, and nothing follows yet.
-- The two Argent Medics are different NPCs, so Bleeding Edge carries its own
-- place.

SM.ForeverFallenSkyborneData = {
    title = "The Fallen Skyborne",
    description = "Where the Thondroril River runs between the Western and Eastern Plaguelands, two Skyborne lie dead on the bank, still locked together the way they fell. Skyborne are a long way from home here, and elves don't usually fight like that.\n\nFollow the river to its source, and the clues from Light's Hope to the road to Quel'Thalas. Somebody died over whatever happened up there, and somebody would rather you stopped asking.",
    zone = "Eastern Plaguelands",
    expansion = "Classic",
    recommendedLevel = { min = 57, max = 60 },
    requiredLevel = 53,
    gameVersions = { forever = true },
    achievements = {},
    color = { 0.62, 0.66, 0.80 },
    icon = 133375,  -- the Shen'dorei Signet, one of the rewards at the end
    adventureCoverTexture = 7950679,  -- Zephras Isle's loading screen: the Skyborne's home
    adventureCoverTexCoords = { 0, 1, 0.1592, 0.8408 },  -- the picture, between its transparent bands
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 7790, name = "River Ends", npc = "Fallen Skyborne", location = "the bank of the Thondroril River, just north of the bridge, Eastern Plaguelands", gameVersions = { forever = true } },
    startMapID = 1423,
    startX = 0.0800,
    startY = 0.5540,

    npcLocations = {
        ["Fallen Skyborne"] = { mapID = 1423, x = 0.0800, y = 0.5540, location = "the bank of the Thondroril River, just north of the bridge, Eastern Plaguelands" },
        ["Argent Wayfinder"] = { mapID = 1423, x = 0.0400, y = 0.3300, location = "the source of the Thondroril River, below the falls, Eastern Plaguelands" },
        ["Argent Medic"] = { mapID = 1423, x = 0.8040, y = 0.5780, location = "Light's Hope Chapel, Eastern Plaguelands" },
        ["Adon"] = { mapID = 1423, x = 0.5080, y = 0.1140, location = "northwest of the ruins of Northdale, on the road to Quel'Thalas, Eastern Plaguelands" },
    },

    npcDisplayIDs = {
        -- From Wowhead's WoW Forever data.
        ["Fallen Skyborne"] = 146359,
        ["Argent Medic"] = 16108,  -- both of them
        ["Adon"] = 11671,
    },

    chapters = {
        {
            chapter = "River Ends",
            summary = "Two Skyborne lie dead on the bank of the Thondroril River, just north of the bridge into the Eastern Plaguelands. Whatever set them on each other may have come down with the water. Look around, then follow the river north to its source.",
            recap = "You don't see many Skyborne in the Plaguelands. I found two at once, down by the river, and as far as I could tell, each had killed the other. Skyborne are usually reserved to a fault. This was not reserved.\n\nI followed the river north to where it comes pouring off the rocks. Below the falls lay what was left of somebody else, with a shred of black cloth still clinging to the remains, trimmed in silver. Whoever it was had gone in upstream and over the top. A Plague Eater came up out of the muck to claim the place, and I had to argue the point.\n\nI took the cloth and the hilt of a broken elven weapon to Light's Hope Chapel. If anyone could put a name to the dead in these lands, it was the Argent Dawn. They get the practice.",
            quests = {
                { id = 7790, name = "River Ends", npc = "Fallen Skyborne", gameVersions = { forever = true } },
                { id = 8152, name = "Rapid Escape", npc = "Argent Wayfinder", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "Hailen's Last Report",
            summary = "The Argent Dawn medic at Light's Hope Chapel has a guess about the remains below the falls: Hailen, one of their scouts. The medic at their other field camp, northwest of Blackwood Lake, would know where Hailen was headed.",
            recap = "The medic at Light's Hope looked over what I'd brought and called it dark tidings. One of their scouts, Hailen, came back to camp every couple of weeks, and from what I described, the remains could well have been hers. The two dead Skyborne were news to everyone.\n\nSo I went on to the Argent Dawn's other camp, northwest of Blackwood Lake, where they see the worst cases in all the Plaguelands. The medic there asked if I was the reinforcements. I've rarely let anyone down so fast.\n\nHailen had told them she was only going to survey the north reaches. Her last report was about Quel'Lithien Lodge, the high elf rangers' stronghold up that way. The medic promised a proper burial for whoever it was, and pointed me to a high elf named Adon, by the road to Quel'Thalas, who'd know about elves moving through those hills.",
            quests = {
                { id = 97986, name = "Argent Arbiter", npc = "Argent Medic", gameVersions = { forever = true }, afterQuest = 8152 },
                { id = 98109, name = "Bleeding Edge", npc = "Argent Medic", location = "the Argent Dawn field camp northwest of Blackwood Lake, Eastern Plaguelands", mapID = 1423, x = 0.4040, y = 0.3520, gameVersions = { forever = true } },
            },
        },
        {
            chapter = "Not of One Line",
            summaryAlliance = "Adon, the high elf on the road to Quel'Thalas, knows Skyborne cloth when he sees it, and he remembers the day the cliffs came down near his home. He wants what he heard that day taken to a Skyborne he once knew: Saera Wirraway of the High Order, in the Park in Stormwind City.",
            summaryHorde = "Adon, the high elf on the road to Quel'Thalas, knows Skyborne cloth when he sees it, and he remembers the day the cliffs came down near his home. He wants what he heard that day taken to a Skyborne he once knew: Corswyn Aseril, a windshaper, in the Valley of Wisdom in Orgrimmar.",
            recapAlliance = "Adon knew the cloth the moment he saw it: Shen'dorei, Skyborne work. The rest took him longer.\n\nAround the time the cliffs came down along the road to Quel'Thalas, he'd heard elven ballistae firing, close enough that the bolts struck near his home. He ran. Over the noise behind him came shouting in what could only be the Skyborne tongue. He caught three words: traitor, blood, enemy.\n\nHe sent me to Saera Wirraway of the High Order in Stormwind. They weren't of one line, he said, but they had once shared a heart for answers. Saera asked if I was lost. Then she called it all \"the ramblings of an elixir-addled brain,\" said Skyborne had no reason to be involved with Quel'Thalas, and told me to get out of her sight.\n\nI went. But there are three dead on that river, and somebody knows why, even if Saera isn't saying.",
            recapHorde = "Adon knew the cloth the moment he saw it: Shen'dorei, Skyborne work. The rest took him longer.\n\nAround the time the cliffs came down along the road to Quel'Thalas, he'd heard elven ballistae firing, close enough that the bolts struck near his home. He ran. Over the noise behind him came shouting in what could only be the Skyborne tongue. He caught three words: traitor, blood, enemy.\n\nHe sent me to Corswyn Aseril, a windshaper in Orgrimmar's Valley of Wisdom. They weren't of one line, he said, but their hearts had once sought the same truth. Corswyn heard me out and told me the workings of her people were none of my business. Then she suggested I remember that this trail had started with dead bodies, not living ones.\n\nI've had friendlier warnings. But there are three dead on that river, and somebody knows why, even if Corswyn isn't saying.",
            quests = {
                { id = 97987, name = "Stormwind's High Order", npc = "Adon", faction = "Alliance", gameVersions = { forever = true }, afterQuest = 98109 },
                { id = 97988, name = "Orgrimmar's Windshapers", npc = "Adon", faction = "Horde", gameVersions = { forever = true }, afterQuest = 98109 },
            },
        },
    },
}
