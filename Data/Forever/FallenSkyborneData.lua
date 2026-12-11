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
            summary = "Where the Thondroril River crosses into the Eastern Plaguelands, just north of the bridge, two Skyborne lie dead on the bank. They seem to have killed each other, and their bags and gear are scattered along the shore. Whatever started it may have come down the river. Follow it north to its source and see what the water left behind.",
            recap = "Just north of the bridge over the Thondroril, two Skyborne lay dead on the riverbank, still locked together the way they'd fallen. Skyborne are usually reserved to a fault. These two had gone at each other as if nothing else in the world mattered, and their bags and gear lay strewn along the shore.\n\nI followed the river north to where it comes pouring down off the rocks into the Plaguelands. Below the falls, on the soggy bank, lay what was left of somebody else, badly decomposed. Whoever it was had gone into the river upstream and over the waterfall, and a shred of black cloth with silver trim still clung to the remains. Elven gear lay scattered among the rocks. A Plague Eater came up out of the muck to claim the place, and I had to argue the point.\n\nI took the scrap of cloth and the hilt of a broken elven weapon and set off for Light's Hope Chapel. If anyone could put a name to the dead in these lands, it was the Argent Dawn.",
            quests = {
                { id = 7790, name = "River Ends", npc = "Fallen Skyborne", gameVersions = { forever = true } },
                { id = 8152, name = "Rapid Escape", npc = "Argent Wayfinder", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "Hailen's Last Report",
            summary = "At Light's Hope Chapel, an Argent Dawn medic thinks the remains below the falls may be Hailen's, one of their scouts. The medic at the Argent Dawn's other field camp, northwest of Blackwood Lake, knows where Hailen was headed, and the trail leads on from there to a high elf named Adon, who lives northwest of the ruins of Northdale, on the road to Quel'Thalas.",
            recap = "At Light's Hope an Argent medic looked over what I'd brought and called it dark tidings. One of their scouts, Hailen, covered the outskirts and the highlands and came back to camp every couple of weeks. From what I described, the remains could well have been hers. Two dead Skyborne at the river, though, were news to everyone.\n\nThe medic sent me to the Argent Dawn's other field camp, northwest of Blackwood Lake, where they see the worst cases in all the Plaguelands. The medic there was mostly glad to see anyone at all and asked if I was the reinforcements. Hailen had told them she was only going to survey the north reaches, and her last report had been about Quel'Lithien Lodge, the high elf rangers' stronghold up that way. So if it was her in the river, there was more to the story.\n\nThe medic promised a proper burial for whoever it was, and pointed me north to a high elf named Adon, who lives by the road to Quel'Thalas and would know more than anyone about elves moving through those hills.",
            quests = {
                { id = 97986, name = "Argent Arbiter", npc = "Argent Medic", gameVersions = { forever = true }, afterQuest = 8152 },
                { id = 98109, name = "Bleeding Edge", npc = "Argent Medic", location = "the Argent Dawn field camp northwest of Blackwood Lake, Eastern Plaguelands", mapID = 1423, x = 0.4040, y = 0.3520, gameVersions = { forever = true } },
            },
        },
        {
            chapter = "Not of One Line",
            summaryAlliance = "Adon, the high elf on the road to Quel'Thalas, knows Skyborne cloth when he sees it, and he remembers the day the cliffs came down near his home. He wants what he heard that day taken to a Skyborne he once knew: Saera Wirraway of the High Order, in the Park in Stormwind City.",
            summaryHorde = "Adon, the high elf on the road to Quel'Thalas, knows Skyborne cloth when he sees it, and he remembers the day the cliffs came down near his home. He wants what he heard that day taken to a Skyborne he once knew: Corswyn Aseril, a windshaper, in the Valley of Wisdom in Orgrimmar.",
            recapAlliance = "Adon knew the fabric the moment he saw it: Shen'dorei, Skyborne work. It wasn't what he'd expected a visit about, and it took him a while to say the rest.\n\nAround the time the cliffs along the road to Quel'Thalas collapsed, he'd heard elven ballistae firing, close enough that the bolts struck near his home. He ran, and left an avalanche of trees and rubble behind him. Over the noise he heard shouting in what could only have been the Skyborne tongue, harsh even to his ear. He caught three words: traitor, blood, enemy.\n\nHe sent me to Saera Wirraway, a Skyborne of the High Order in Stormwind. They weren't of one line, he said, but they had once shared a heart for answers. Saera asked if I was lost. Then she called the whole thing \"the ramblings of an elixir-addled brain.\" Skyborne had no reason at all to be involved with Quel'Thalas, she said, and to suggest the High Order or the Windshapers were using others for their own ends was an insult she would hear no more of. Then she told me to get out of her sight.\n\nI went. But two Skyborne killed each other over something on that river, and somebody went over the falls. Somebody knows why, even if Saera Wirraway isn't saying.",
            recapHorde = "Adon knew the fabric the moment he saw it: Shen'dorei, Skyborne work. It wasn't what he'd expected a visit about, and it took him a while to say the rest.\n\nAround the time the cliffs along the road to Quel'Thalas collapsed, he'd heard elven ballistae firing, close enough that the bolts struck near his home. He ran, and left an avalanche of trees and rubble behind him. Over the noise he heard shouting in what could only have been the Skyborne tongue, harsh even to his ear. He caught three words: traitor, blood, enemy.\n\nHe sent me to Corswyn Aseril, a windshaper in Orgrimmar's Valley of Wisdom. They weren't of one line, he said, but their hearts had once sought the same truth. Corswyn heard me out and told me that since I wasn't a windshaper, the workings of her people were none of my business. Then she suggested I remember that this trail had started with dead bodies, not living ones.\n\nI've had friendlier warnings. But two Skyborne killed each other over something on that river, and somebody went over the falls. Somebody knows why, even if Corswyn Aseril isn't saying.",
            quests = {
                { id = 97987, name = "Stormwind's High Order", npc = "Adon", faction = "Alliance", gameVersions = { forever = true }, afterQuest = 98109 },
                { id = 97988, name = "Orgrimmar's Windshapers", npc = "Adon", faction = "Horde", gameVersions = { forever = true }, afterQuest = 98109 },
            },
        },
    },
}
