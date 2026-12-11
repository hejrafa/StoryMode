local addonName, SM = ...

-- The shorthand players type for a dungeon or raid ("brd", "ubrs"), so the
-- story list's search (Code/UI/StorySearch.lua) finds a quest by it as well as
-- by the name its card shows. The shorthand is English, as most players type
-- it whatever their client's language.

-- By the dungeon's area, as Data/Forever/ForeverQuestInstances.lua gives it.
-- Forever's own dungeons have no settled shorthand yet.
SM.InstanceShorthands = {
    [2437] = "rfc",          -- Ragefire Chasm
    [718] = "wc",            -- Wailing Caverns
    [1581] = "dm vc",        -- The Deadmines
    [209] = "sfk",           -- Shadowfang Keep
    [719] = "bfd",           -- Blackfathom Deeps
    [717] = "stocks",        -- The Stockade
    [721] = "gnomer",        -- Gnomeregan
    [491] = "rfk",           -- Razorfen Kraul
    [796] = "sm",            -- Scarlet Monastery
    [722] = "rfd",           -- Razorfen Downs
    [1337] = "ulda",         -- Uldaman
    [1176] = "zf",           -- Zul'Farrak
    [2100] = "mara",         -- Maraudon
    [1477] = "st sunken",    -- The Temple of Atal'Hakkar (the Sunken Temple)
    [1584] = "brd",          -- Blackrock Depths
    [1583] = "brs",          -- Blackrock Spire
    [2557] = "dm",           -- Dire Maul
    [2057] = "scholo",       -- Scholomance
    [2017] = "strat",        -- Stratholme
    [2159] = "ony",          -- Onyxia's Lair
    [2717] = "mc",           -- Molten Core
    [2677] = "bwl",          -- Blackwing Lair
    [1977] = "zg",           -- Zul'Gurub
}

-- Dungeons whose parts are run on their own: the part a quest is done in, by
-- quest ID. A quest done outside, in more than one part or anywhere in the
-- dungeon has only the dungeon's shorthand.
SM.InstanceWingShorthands = {
    -- Blackrock Spire: Lower (lbrs) and Upper (ubrs).
    [4701] = "lbrs",         -- Put Her Down
    [4724] = "lbrs",         -- The Pack Mistress
    [4729] = "lbrs",         -- Kibler's Exotic Pets
    [4742] = "lbrs",         -- Seal of Ascension (the three gemstones)
    [4764] = "lbrs",         -- Doomrigger's Clasp
    [4768] = "lbrs",         -- The Darkstone Tablet
    [4788] = "lbrs",         -- The Final Tablets
    [4862] = "lbrs",         -- En-Ay-Es-Tee-Why
    [4866] = "lbrs",         -- Mother's Milk
    [4867] = "lbrs",         -- Urok Doomhowl
    [4903] = "lbrs",         -- Warlord's Command
    [4981] = "lbrs",         -- Operative Bijou
    [5081] = "lbrs",         -- Maxwell's Mission
    [5089] = "lbrs",         -- General Drakkisath's Command
    [5306] = "lbrs",         -- Snakestone of the Shadow Huntress
    [4734] = "ubrs",         -- Egg Freezing
    [4735] = "ubrs",         -- Egg Collection
    [4974] = "ubrs",         -- For The Horde!
    [5102] = "ubrs",         -- General Drakkisath's Demise
    [5127] = "ubrs",         -- The Demon Forge
    [5160] = "ubrs",         -- The Matron Protectorate
    [6502] = "ubrs",         -- Drakefire Amulet
    [6569] = "ubrs",         -- Oculus Illusions
    [6602] = "ubrs",         -- Blood of the Black Dragon Champion
    [7761] = "ubrs",         -- Blackhand's Command
    [8995] = "ubrs",         -- Mea Culpa, Lord Valthalak

    -- Dire Maul: East (Warpwood Quarter), West (Capital Gardens) and North
    -- (Gordok Commons).
    [7441] = "dme east",     -- Pusillin and the Elder Azj'Tordin
    [7463] = "dme east",     -- Arcane Refreshment
    [7488] = "dme east",     -- Lethtendris's Web
    [7489] = "dme east",     -- Lethtendris's Web
    [7581] = "dme east",     -- The Prison's Bindings
    [7461] = "dmw west",     -- The Madness Within
    [7481] = "dmw west",     -- Elven Legends
    [7482] = "dmw west",     -- Elven Legends
    [7631] = "dmw west",     -- Dreadsteed of Xoroth
    [7877] = "dmw west",     -- The Treasure of the Shen'dralar
    [98830] = "dmw west",    -- The Broken Glaive
    [5518] = "dmn north",    -- The Gordok Ogre Suit
    [5525] = "dmn north",    -- Free Knot!
    [5528] = "dmn north",    -- The Gordok Taste Test
    [7703] = "dmn north",    -- Unfinished Gordok Business

    -- Scarlet Monastery: Graveyard, Library, Armory and Cathedral.
    [1051] = "gy",           -- Vorrel's Revenge
    [1049] = "lib",          -- Compendium of the Fallen
    [1050] = "lib",          -- Mythology of the Titans
    [1160] = "lib",          -- Test of Lore
    [1951] = "lib",          -- Rituals of Power
    [1048] = "lib arm cath", -- Into The Scarlet Monastery
    [1053] = "lib arm cath", -- In the Name of the Light

    -- Stratholme: the living side (the Scarlet Bastion) and the undead side
    -- (Baron Rivendare's).
    [5122] = "live",         -- The Medallion of Faith
    [5251] = "live",         -- The Archivist
    [5262] = "live",         -- The Truth Comes Crashing Down
    [5848] = "live",         -- Of Love and Family
    [5125] = "ud",           -- Aurius' Reckoning
    [5213] = "ud",           -- The Active Agent
    [5263] = "ud",           -- Above and Beyond
    [5307] = "ud",           -- Corruption
    [6163] = "ud",           -- Ramstein
    [8945] = "ud",           -- Dead Man's Plea
}
