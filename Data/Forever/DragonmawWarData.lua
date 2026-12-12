local addonName, SM = ...

-- =============================================================================
-- WoW Forever: The Dragonmaw War
-- Captain Stoutfist's fight with the Dragonmaw in the Wetlands: the classic
-- Nek'rosh chain, which Forever extends, and Forever's new quests with Howin
-- Kindfeather at Dragonmaw Retreat.
-- =============================================================================
--
-- The Angerfang Encampment: Valstag Ironjaw in Menethil Harbor sends the
-- player to Captain Stoutfist (Report to Captain Stoutfist, 473), whose
-- chain is War Banners (464), From the Ashes (98221, Forever's: burn the
-- attack plans for Menethil Harbor, Thelsamar, Southshore and Ironforge),
-- Nek'rosh's Gambit (465, burn the catapults) and Defeat Nek'rosh (474,
-- from the catapult). Wowhead's series for 464 lists them in that order.
-- Valstag's Spoils of War (98197) and Old Habits (98223, a Tattered Spellbook
-- in the encampment, for Stoutfist) stand on their own: optional.
-- Dragonmaw Retreat: Stoutfist's This Land Was Their Land (98230) sends the
-- player to Howin Kindfeather by the road east; James Halloran's series is
-- Crocs of the Sky (98072) > Crimson Crate Delivery (98240, to Howin) >
-- Razormaw Needling (98245). Howin also gives Trying Times (98246), Death to
-- the Dragonmaw (98291) and Stopping the Cycle (98297, the Subdued
-- Dragonspawn at the Dragonmaw Gates); Forced Disarmament (98293) starts
-- from Dragonmaw Armaments at the retreat and ends with Stoutfist. Their
-- order past Halloran's series is by level, as Wowhead lists no series.
-- Positions from Wowhead's WoW Forever tooltips. Alliance only: every quest
-- here is.

SM.ForeverDragonmawWarData = {
    title = "The Dragonmaw War",
    description = "The Dragonmaw have dug in at the Angerfang Encampment in the Wetlands, and Captain Stoutfist in Menethil Keep has counted enough war banners to know what comes next. Their plans reach a good deal further than Menethil.\n\nFurther east, by the road, a dwarf named Howin Kindfeather has been watching what the Dragonmaw are doing at their retreat, and he likes it even less.",
    zone = "Wetlands",
    faction = "Alliance",
    expansion = "Classic",
    recommendedLevel = { min = 28, max = 34 },
    requiredLevel = 18,
    gameVersions = { forever = true },
    achievements = {},
    color = { 0.62, 0.30, 0.24 },
    icon = "Interface\\Icons\\INV_Banner_03",  -- the Dragonmaw War Banner's icon
    adventureCoverTexture = 7963776,  -- WoW Forever's Eastern Kingdoms loading screen: the Wetlands have none of their own
    adventureCoverTexCoords = { 0, 1, 0.1592, 0.8408 },  -- the picture, between its transparent bands
    adventureCoverIsLoadingScreen = true,

    startQuest = { id = 473, name = "Report to Captain Stoutfist", npc = "Valstag Ironjaw", location = "Menethil Harbor, Wetlands", gameVersions = { forever = true } },
    startMapID = 1437,
    startX = 0.1000,
    startY = 0.5680,

    npcLocations = {
        ["Valstag Ironjaw"] = { mapID = 1437, x = 0.1000, y = 0.5680, location = "Menethil Harbor, Wetlands" },
        ["Captain Stoutfist"] = { mapID = 1437, x = 0.0980, y = 0.5740, location = "Menethil Keep, Wetlands" },
        ["Dragonmaw Catapult"] = { mapID = 1437, x = 0.4740, y = 0.4690, location = "the Angerfang Encampment, Wetlands" },
        ["Tattered Spellbook"] = { mapID = 1437, x = 0.5340, y = 0.5440, location = "the Angerfang Encampment, Wetlands" },
        ["James Halloran"] = { mapID = 1437, x = 0.0860, y = 0.5560, location = "Menethil Harbor, Wetlands" },
        ["Howin Kindfeather"] = { mapID = 1437, x = 0.4940, y = 0.4200, location = "by the road east of Menethil Harbor, Wetlands" },
        ["Dragonmaw Armaments"] = { mapID = 1437, x = 0.5880, y = 0.4510, location = "Dragonmaw Retreat, Wetlands" },
    },

    npcDisplayIDs = {
        -- From AzerothCore's creature_template_model (James Halloran's
        -- matches Lost in the Thicket's).
        ["Valstag Ironjaw"] = 3480,
        ["Captain Stoutfist"] = 5409,
        ["James Halloran"] = 1408,
        -- From Wowhead's WoW Forever data.
        ["Howin Kindfeather"] = 11740,
    },

    chapters = {
        {
            chapter = "The Angerfang Encampment",
            summary = "Valstag Ironjaw in Menethil Harbor has work for you, and it starts with a report to Captain Stoutfist in Menethil Keep. The Dragonmaw are massing at the Angerfang Encampment under a good many war banners, and the captain wants to know what for.",
            recap = "Captain Stoutfist had been counting Dragonmaw war banners and not liking the number. So I went up to the Angerfang Encampment and lowered it by eight.\n\nThen I found their plans. Menethil Harbor, I'd expected. But there were four sets, and the others were for Thelsamar, Southshore and Ironforge. That's an army in a swamp, planning to knock on a mountain. I burned all four.\n\nThe captain sent me back with dwarven tinder for the catapults, and they went up beautifully. Beside them lay their orders, and the orders led to Chieftain Nek'rosh himself, which made the next errand simple. Stoutfist got the chieftain's head, and a good deal less to count.",
            quests = {
                { id = 98197, name = "Spoils of War", npc = "Valstag Ironjaw", optional = true, gameVersions = { forever = true }, recap = "Before the fighting, Valstag Ironjaw had me gathering Khaz Modan timber and iron from around Menethil Harbor: six loads of timber and thirty of iron. The harbor has been patched together out of older wars for a long time." },
                { id = 473, name = "Report to Captain Stoutfist", npc = "Valstag Ironjaw", gameVersions = { forever = true } },
                { id = 464, name = "War Banners", npc = "Captain Stoutfist", gameVersions = { forever = true } },
                { id = 98221, name = "From the Ashes", npc = "Captain Stoutfist", gameVersions = { forever = true } },
                { id = 465, name = "Nek'rosh's Gambit", npc = "Captain Stoutfist", gameVersions = { forever = true } },
                { id = 474, name = "Defeat Nek'rosh", npc = "Dragonmaw Catapult", gameVersions = { forever = true } },
                { id = 98223, name = "Old Habits", npc = "Tattered Spellbook", optional = true, parallel = true, gameVersions = { forever = true }, recap = "In the Angerfang Encampment I found a tattered spellbook, which is not what you expect to find in an orc war camp, and I took it to Captain Stoutfist. He didn't look surprised." },
            },
        },
        {
            chapter = "Dragonmaw Retreat",
            summary = "East of Menethil Harbor, along the road, a dwarf named Howin Kindfeather is keeping watch on the Dragonmaw at their retreat. Captain Stoutfist can send you to him. If you're going that way, James Halloran at the harbor has a crate for him, too.",
            recap = "Howin Kindfeather keeps watch on the Dragonmaw from the side of the road, which is closer than I'd have camped. I turned up with a crate for him from James Halloran, and he put me straight to work.\n\nIt began with razormaws. He wanted their teeth, and then he wanted their eggs. Perfect ones only. There's no calm way to check an egg for flaws while its mother is watching.\n\nAfter that we got to what he was really there for. I went through Dragonmaw Retreat, and what the orcs there had been fighting with went back to Captain Stoutfist by the armful.\n\nAt their gates the Dragonmaw kept a dragonspawn, subdued. Howin wanted the cycle stopped, and there was only one way to stop it. I was quick about it.",
            quests = {
                { id = 98230, name = "This Land Was Their Land", npc = "Captain Stoutfist", gameVersions = { forever = true } },
                { id = 98072, name = "Crocs of the Sky", npc = "James Halloran", parallel = true, gameVersions = { forever = true } },
                { id = 98240, name = "Crimson Crate Delivery", npc = "James Halloran", afterQuest = 98072, gameVersions = { forever = true } },
                { id = 98245, name = "Razormaw Needling", npc = "Howin Kindfeather", afterQuest = 98240, gameVersions = { forever = true } },
                { id = 98246, name = "Trying Times", npc = "Howin Kindfeather", gameVersions = { forever = true } },
                { id = 98291, name = "Death to the Dragonmaw", npc = "Howin Kindfeather", gameVersions = { forever = true } },
                { id = 98293, name = "Forced Disarmament", npc = "Dragonmaw Armaments", gameVersions = { forever = true } },
                { id = 98297, name = "Stopping the Cycle", npc = "Howin Kindfeather", gameVersions = { forever = true } },
            },
        },
    },
}
