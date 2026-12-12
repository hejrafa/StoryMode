local addonName, SM = ...

-- =============================================================================
-- WoW Forever: Shen'dralas
-- The Magram-Gelkis feud spills into the Valley of Bones, and the old elven
-- ruins of Shen'dralas wake around it.
-- =============================================================================
--
-- The Magram and Gelkis lines are a reputation choice, not a faction split:
-- each player follows one clan. Their quests are marked path = "Magram" or
-- "Gelkis". Once the player has done more for one clan than for the other, only
-- that clan's quests, intros and journal entries show (SM.GetTakenPath).

SM.ForeverShendralasData = {
    id = "shen-dralas",  -- from its earlier title, "Shen'dralas": saved progress and share links use it
    title = "The Valley of Bones",
    description = "The old feud between the Magram and the Gelkis has spilled into Shen'dralas, where elven ruins hide a valley of bones and a dark magic that answers to whoever reaches for it. Whichever clan you call friend, the dead there will not stay quiet.\n\nBeyond the centaur battle lines, cracked pylons hum in the forest, a reclusive order of elves still keeps its temple, a gardener wonders what became of the treants she left to guard her flowers, and a blacksmith, dead for thousands of years, still can't finish one sword.",
    zone = "Desolace / Shen'dralas",
    expansion = "Classic",
    recommendedLevel = { min = 33, max = 49 },
    requiredLevel = 30,
    gameVersions = { forever = true },
    achievements = {},
    color = { 0.56, 0.48, 0.66 },
    icon = "Interface\\Icons\\Spell_Shadow_RaiseDead",
    adventureCoverTexture = 131850,  -- Maraudon, Desolace's dungeon
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 1369, name = "Broken Tears", npc = "Warug", location = "Magram Village, Desolace" },
    startMapID = 1443,
    startX = 0.7480,
    startY = 0.6800,

    npcLocations = {
        ["Warug"] = { mapID = 1443, x = 0.7480, y = 0.6800, location = "Magram Village, Desolace" },
        ["Uthek the Wise"] = { mapID = 1443, x = 0.3620, y = 0.7920, location = "Gelkis Village, Desolace" },
        ["Captain Pentigast"] = { mapID = 1443, x = 0.6640, y = 0.1080, location = "Nijel's Point, Desolace" },
        ["Gurda Wildmane"] = { mapID = 1443, x = 0.5620, y = 0.5940, location = "Ghost Walker Post, Desolace" },
        -- Wowhead's WoW Forever NPC page (254717).
        ["Vindael"] = { mapID = 2652, x = 0.4200, y = 0.7880, location = "the temple, Shen'dralas" },
    },

    npcDisplayIDs = {
        -- Quest givers' models from the cmangos Classic database.
        ["Warug"] = 1258,
        ["Uthek the Wise"] = 4875,
        -- Quest givers' models from Wowhead's WoW Forever data.
        ["Orgrul"] = 9433,
        ["Nerlokh"] = 9422,
        ["Rokren"] = 9436,
        ["Hagiak"] = 9430,
        ["Mordent Evenshade"] = 30120,
        ["Historian Biraxas"] = 138905,
        ["Mithera"] = 138264,
        ["Woodwyrd"] = 138335,
        ["Kog'thug the Brave"] = 143817,
        ["Vindael"] = 138358,
        ["Captain Pentigast"] = 4693,
        ["Gurda Wildmane"] = 4695,
    },

    chapters = {
        {
            chapter = "The Valley of Bones",
            summaryAlliance = "Two centaur clans, the Magram and the Gelkis, have feuded for generations. Captain Pentigast at Nijel's Point wants the Alliance to have a friend in one of them. Which one is up to you. Either way, the road leads to the Valley of Bones.",
            summaryHorde = "Two centaur clans, the Magram and the Gelkis, have feuded for generations. Gurda Wildmane at Ghost Walker Post wants the Horde to have a friend in one of them. Which one is up to you. Either way, the road leads to the Valley of Bones.",
            summaryByPath = {
                Magram = "You've thrown in with the Magram. Warug, at Magram Village in southeastern Desolace, has no patience for the Gelkis, their sacred mother or anyone who needs protecting. Make yourself useful, and the clan may show you what it found in the Valley of Bones.",
                Gelkis = "You've thrown in with the Gelkis. Uthek the Wise, the shaman at Gelkis Village in southwestern Desolace, listens to the earth and fears the Magram are up to something. Win her trust, and the road leads to the Valley of Bones.",
            },
            recapByPath = {
                Magram = "I threw in with the Magram, who'll tell you they're the strongest clan in Desolace before you've said hello. Warug wanted a crown to go with that, so I brought one back from a crypt in the Badlands. That earned me a look at the clan's great discovery, courtesy of a big, stinky centaur named Orgrul. Those are Warug's words. I'd have said big.\n\nThe discovery was the Valley of Bones, where skeletons claw their way up out of the ground. Not centaur skeletons, either. The Magram saw an army. Orgrul wanted bones to build it with, gently cursed, and exactly four hundred and twenty-six of them. Somebody there can count.\n\nThen Orgrul made me a staff and sent me back in to help the dead up. Most came along nicely. The rest I put down again. The Magram were keeping Gelkis prisoners in there, too. They aren't anymore.",
                Gelkis = "I threw in with the Gelkis. Their shaman, Uthek the Wise, listens to what the earth whispers, and it whispered that I should walk to the Swamp of Sorrows and take a red crystal from somebody who wasn't done with it. The earth doesn't have to do the walking.\n\nThen word came from the Valley of Bones, where skeletons were clawing up out of the ground. Not centaur skeletons, either. A scout named Nerlokh had been watching the necromancers, had recognized something, and couldn't bear to say it aloud. So I brought back some of their robes. They were Gelkis robes.\n\nUthek didn't waste time being shocked. Out of the red crystal and the tears her clan holds sacred, she made a staff that could break a curse, and I tried it on a skull, by a pond near the village. It worked. That left the rest of the valley.",
            },
            quests = {
                -- Each clan is a path of its own (SM.GetTakenPath): the one the
                -- player has gone further with shows, and the other hides.
                -- Magram
                { id = 1385, name = "Brutal Politics", npc = "Captain Pentigast", faction = "Alliance", path = "Magram", gameVersions = { forever = true } },
                { id = 1386, name = "Assault on the Kolkar", npc = "Warug", faction = "Alliance", path = "Magram", gameVersions = { forever = true } },
                { id = 1367, name = "Magram Alliance", npc = "Gurda Wildmane", faction = "Horde", path = "Magram", gameVersions = { forever = true } },
                { id = 1369, name = "Broken Tears", npc = "Warug", path = "Magram", gameVersions = { forever = true } },
                { id = 92743, name = "A Conqueror's Crown", npc = "Warug", path = "Magram", gameVersions = { forever = true } },
                { id = 92841, name = "Valley of Bones", npc = "Warug", path = "Magram", gameVersions = { forever = true } },
                { id = 92844, name = "Mountain of Bones", npc = "Orgrul", location = "the northern entrance to the Valley of Bones, Shen'dralas", path = "Magram", gameVersions = { forever = true } },
                { id = 92846, name = "Outcast Necromancers", location = "the Valley of Bones, Shen'dralas", parallel = true, path = "Magram", gameVersions = { forever = true }, afterQuest = 92841 },
                { id = 92847, name = "Corrupting Tears", npc = "Orgrul", location = "the northern entrance to the Valley of Bones, Shen'dralas", path = "Magram", gameVersions = { forever = true }, afterQuest = 92844 },
                { id = 92873, name = "Proof of Concept", npc = "Orgrul", location = "the northern entrance to the Valley of Bones, Shen'dralas", path = "Magram", gameVersions = { forever = true } },
                { id = 92893, name = "No Mercy for the Weak", npc = "Orgrul", location = "the northern entrance to the Valley of Bones, Shen'dralas", path = "Magram", gameVersions = { forever = true } },
                { id = 92894, name = "Bone Raising", npc = "Orgrul", location = "the northern entrance to the Valley of Bones, Shen'dralas", parallel = true, path = "Magram", gameVersions = { forever = true }, afterQuest = 92873 },
                -- Gelkis
                { id = 1382, name = "Strange Alliance", npc = "Captain Pentigast", faction = "Alliance", parallel = true, path = "Gelkis", gameVersions = { forever = true } },
                { id = 1384, name = "Raid on the Kolkar", npc = "Uthek the Wise", faction = "Alliance", path = "Gelkis", gameVersions = { forever = true } },
                { id = 1368, name = "Gelkis Alliance", npc = "Gurda Wildmane", faction = "Horde", parallel = true, path = "Gelkis", gameVersions = { forever = true } },
                { id = 1370, name = "Stealing Supplies", npc = "Uthek the Wise", path = "Gelkis", gameVersions = { forever = true } },
                { id = 1373, name = "Ongeku", npc = "Uthek the Wise", parallel = true, path = "Gelkis", gameVersions = { forever = true }, afterQuest = 1370 },
                { id = 93034, name = "Valley of Bones", npc = "Uthek the Wise", path = "Gelkis", gameVersions = { forever = true } },
                { id = 93035, name = "Ravaging Ravagers", npc = "Nerlokh", location = "the southern entrance to the Valley of Bones, Shen'dralas", path = "Gelkis", gameVersions = { forever = true } },
                { id = 93037, name = "Outing Outcasts", npc = "Nerlokh", location = "the southern entrance to the Valley of Bones, Shen'dralas", parallel = true, path = "Gelkis", gameVersions = { forever = true }, afterQuest = 93034 },
                { id = 93041, name = "Facing the Truth", npc = "Nerlokh", location = "the southern entrance to the Valley of Bones, Shen'dralas", path = "Gelkis", gameVersions = { forever = true }, afterQuest = 93035 },
                { id = 93044, name = "A Cleansing Cry", npc = "Uthek the Wise", path = "Gelkis", gameVersions = { forever = true } },
                { id = 93045, name = "Test Your Theory", npc = "Uthek the Wise", path = "Gelkis", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "Khan Jehn",
            requiredLevel = 35,
            summary = "Neither clan is finished with the Valley of Bones. Ride with the Magram, and Orgrul has work for you at the valley's northern entrance. Ride with the Gelkis, and Nerlokh waits at the southern one. The feud is far from settled.",
            summaryByPath = {
                Magram = "The Magram hold a camp on the far side of the Valley of Bones, and they mean to march on the forest from there. Orgrul, at the valley's northern entrance, wants you in that camp, and wants the quilboar along the way dealt with first.",
                Gelkis = "Not every Gelkis who went missing in the Valley of Bones left by choice. Nerlokh, the scout at the southern entrance, has spotted captives deeper in, and wants you to go back and bring them out.",
            },
            recapByPath = {
                Magram = "The Magram had a camp on the far side of the valley, and there were quilboar in the way. Orgrul told me to look for the thorns and the pigs, and kill a bunch. I've had worse directions.\n\nAt the front, a centaur named Hagiak pointed me at the Gelkis exiles' hideaway and would have doubted my loyalty if I'd asked why. I went, and I carried their supplies back with me, since the Magram saw no reason not to make a profit.\n\nThen I got the news. With everybody off at the front, outsiders working for the Gelkis had walked into Magram Village and killed Khan Jehn. Orgrul wasn't angry. He just handed me back the staff, with rather more in it than last time.\n\nThere's a tent by the village lake. I went in with the staff, and the khan got up. He's had a worse week than I have.",
                Gelkis = "Some of the Gelkis missing in the valley had never gone over to the necromancers. They were prisoners. I got them out, and on the way I used Uthek's staff on the skeletons that were stuck halfway up out of the dirt. I'd want somebody to do it for me.\n\nNerlokh had me look around deeper in, to see how many Magram were out there. A lot of them were. Nerlokh thought about that, and about who it left at home with their khan.\n\nThere wasn't time to ask Uthek, I was told. So I went to Magram Village, where Khan Jehn was nearly alone. A khan who's nearly alone is still a khan. I'd been warned about that, and the warning was fair.\n\nI brought the news to Uthek myself. It seemed only polite, since nobody had asked her first.",
            },
            quests = {
                -- Gelkis
                { id = 93058, name = "Saving Our Own", npc = "Nerlokh", location = "the southern entrance to the Valley of Bones, Shen'dralas", path = "Gelkis", gameVersions = { forever = true }, afterQuest = 93045 },
                { id = 93062, name = "Bone Burying", location = "the southern entrance to the Valley of Bones, Shen'dralas", parallel = true, path = "Gelkis", gameVersions = { forever = true }, afterQuest = 93045 },
                { id = 93122, name = "Checking Things Out", npc = "Nerlokh", location = "the southern entrance to the Valley of Bones, Shen'dralas", path = "Gelkis", gameVersions = { forever = true }, afterQuest = 93058 },
                { id = 93128, name = "Khan Jehn", npc = "Nerlokh", location = "the southern entrance to the Valley of Bones, Shen'dralas", path = "Gelkis", gameVersions = { forever = true } },
                { id = 93125, name = "Going Home", npc = "Rokren", location = "the Outcast Hideaway, Shen'dralas", optional = true, path = "Gelkis", gameVersions = { forever = true }, afterQuest = { 93058, 93062 } },
                -- Magram
                { id = 93066, name = "Bristleback Retreat", npc = "Orgrul", location = "the northern entrance to the Valley of Bones, Shen'dralas", path = "Magram", gameVersions = { forever = true }, afterQuest = { 92893, 92894 } },
                { id = 93072, name = "Long-Term Solutions", npc = "Hagiak", location = "the Magram Front, Shen'dralas", path = "Magram", gameVersions = { forever = true } },
                { id = 93129, name = "Threat of Starvation", npc = "Hagiak", location = "the Magram Front, Shen'dralas", parallel = true, path = "Magram", gameVersions = { forever = true }, afterQuest = 93066 },
                { id = 93188, name = "Return to Orgrul", npc = "Hagiak", location = "the Magram Front, Shen'dralas", path = "Magram", gameVersions = { forever = true }, afterQuest = 93072 },
                { id = 93196, name = "Khan Jehn", npc = "Orgrul", location = "the northern entrance to the Valley of Bones, Shen'dralas", path = "Magram", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "The Shen'dralar Pylons",
            requiredLevel = 35,
            summary = "A cracked crystal pylon stands among the elven ruins of Shen'dralas, past the centaur battle lines, and it's still humming. Ruins don't usually hum. Look for others like it, and for whoever still looks after them.",
            recap = "In the woods past the centaur lines I found a crystal pylon, cracked and humming, and Mordent Evenshade, who wanted it fixed. Its missing pieces had been carried off as trophies to both centaur villages. I took them back. From both.\n\nThen I wandered the woods with a borrowed relic, scooping up loose mana and pouring it into the pylons, and right about the time they hummed properly, the sky changed. Mordent only got round to explaining afterward.\n\nThe temple's historian was still rattled that I'd carried that relic through haunted woods, but not too rattled to send me after a dying protector's crystal heart and point me at an unstable rift. Was there still enough mana here to make new guardians?\n\nI threw it. We found out.",
            quests = {
                { id = 92914, name = "Strange Pylons", location = "a Shen'dralar pylon, Shen'dralas", gameVersions = { forever = true } },
                { id = 96010, name = "Fragments of the Pylons", npc = "Mordent Evenshade", location = "the ruins outside the temple, Shen'dralas", gameVersions = { forever = true } },
                { id = 96018, name = "Powering the Pylons", npc = "Mordent Evenshade", location = "the ruins outside the temple, Shen'dralas", gameVersions = { forever = true } },
                { id = 93016, name = "A Brief History Lesson", npc = "Mordent Evenshade", location = "the ruins outside the temple, Shen'dralas", gameVersions = { forever = true } },
                { id = 93394, name = "Meeting the Magister", npc = "Mordent Evenshade", location = "the ruins outside the temple, Shen'dralas", gameVersions = { forever = true } },
                { id = 99257, name = "A Heart of Crystal", npc = "Historian Biraxas", location = "inside the temple, Shen'dralas", parallel = true, gameVersions = { forever = true }, afterQuest = 93394 },
                { id = 99258, name = "Mana Mania", npc = "Historian Biraxas", location = "inside the temple, Shen'dralas", gameVersions = { forever = true } },
            },
        },
        {
            chapter = "The Forlorn Gardens",
            requiredLevel = 35,
            summary = "Mithera, at the temple in Shen'dralas, once kept a garden nearby and left treants to guard the flowers. Now Mithera wonders what became of them. Go and look in on the Forlorn Gardens. The name isn't encouraging.",
            recap = "Mithera's garden had gone wild and mean, and the necklace that woke its treants was missing from its shrine. Her old friend Woodwyrd was still there, dead and still feeling the flames. I put Woodwyrd out with a vial of water from the depths of Maraudon, which is not a sentence I ever expected to say.\n\nThe thieves were quilboar. Kog'thug the Brave owned up to it, which was brave, I suppose, but the necklace was with Kog'thug's mate now, and the two of them weren't speaking. Peace took a bouquet from the very garden they'd robbed and the blood of Agamaggan from Razorfen Downs. Not Razorfen Kraul. Kog'thug made very sure I knew the difference.\n\nThe necklace went home with its magic spent. Still from her daughter, though.",
            -- Agamaggan's Blood names Razorfen Downs, but its blood is found
            -- outside the dungeon, so its card names none
            -- (forever-quest-instances.mjs leaves it out).
            quests = {
                { id = 93341, name = "Forlorn Gardens", npc = "Mithera", location = "the temple, Shen'dralas", gameVersions = { forever = true }, afterQuest = 93394 },
                { id = 93594, name = "Word of the Woods", npc = "Mithera", location = "the temple, Shen'dralas", gameVersions = { forever = true } },
                { id = 93404, name = "Rot and Regret", npc = "Woodwyrd", location = "the Forlorn Gardens, Shen'dralas", gameVersions = { forever = true } },
                { id = 93601, name = "Passing the Blame", npc = "Woodwyrd", location = "the Forlorn Gardens, Shen'dralas", gameVersions = { forever = true } },
                { id = 93604, name = "Agamaggan's Blood", npc = "Kog'thug the Brave", location = "Bristleback Retreat, Shen'dralas", gameVersions = { forever = true } },
                { id = 93606, name = "Not on Squealing Terms", npc = "Kog'thug the Brave", location = "Bristleback Retreat, Shen'dralas", gameVersions = { forever = true } },
                -- Begun by the Forlorn Necklace (item 260247, Wowhead Forever),
                -- which the card shows in place of a giver.
                { id = 93609, name = "Forlorn Necklace", startItem = 260247, location = "Bristleback Retreat, Shen'dralas", gameVersions = { forever = true } },
                -- Mithera's side errand once the necklace is gone: no chain on
                -- Wowhead and it doesn't move the story, so it's optional, and
                -- last, so the chain's quests done don't mark it passed.
                { id = 93362, name = "What They've Done to My Peonies", npc = "Mithera", location = "the temple, Shen'dralas", optional = true, gameVersions = { forever = true }, afterQuest = 93341 },
            },
        },
        {
            chapter = "The Unfinished Sword",
            requiredLevel = 35,
            summary = "Vindael, a blacksmith at the temple in Shen'dralas, died thousands of years ago with his finest sword still on the anvil. As a ghost he can't lift it, finish it or even move it out of the way, so he wants it carried over to the spirit realm. There's only one way in.",
            recap = "Vindael died before he could finish his best sword, and thousands of years later it was still on his anvil, taunting him. Ghosts can't pick up swords, it turns out, or move them, or work on them. He wanted it carried over to the spirit realm. There's only one way there, so I took the sword off the anvil and died. When I got back up, I was holding a Phantasmal Blade.\n\nWith his anvil free again, Vindael wanted to get back to work right away, and for that he needed iron he could actually touch. He handed me a ghostly pickaxe before I could say no, and I dug spectral ore out of the hillsides around the temple until he had enough.\n\nThen he wanted the blade tested. He admitted a ghost's sword wouldn't be much use to him unless he was fighting other ghosts, so I tried it out on the local wildlife instead. It worked. He let me pick something from his forge for my trouble.",
            -- Vindael only talks to you once the pylons are fixed. The first
            -- step completes when the character dies with the sword in their
            -- bags. 93451 is the same step, told as if an earlier adventurer
            -- had carried the sword over and couldn't bring it back; Wowhead
            -- (2026-12-10) names no giver.
            quests = {
                { id = 93450, altIds = { 93451 }, name = "Phantasmal Problems", npc = "Vindael", location = "the temple, Shen'dralas", gameVersions = { forever = true }, afterQuest = 93394 },
                { id = 93546, name = "Spectral Iron Ore", npc = "Vindael", location = "the temple, Shen'dralas", gameVersions = { forever = true } },
                { id = 96060, name = "Tempered Expectations", npc = "Vindael", location = "the temple, Shen'dralas", gameVersions = { forever = true } },
            },
        },
    },
}
