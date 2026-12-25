-- HIVE CONFIGURATION
-- Release 3.1.0-rc1: Ravager-inspired techno-organic colony.
-- Edit this file only for permanent hardware/palette settings.
-- Owner UUID is registered from the Queen console and stored separately.

local C = {}

C.release = "3.1.0-rc1"
C.protocol = "HIVE_ORGANISM_V4"
C.version = 4

-- If a HIVE control port is placed directly below the Queen computer,
-- this redstone output follows the persisted emergency-stop latch.
C.emergency_control_side = "bottom"

C.heartbeat_interval = 2
C.heartbeat_timeout = 18
C.player_scan_interval = 1

C.player_detector_type = "player_detector"
C.combat_enabled = false -- Sentinel alerts only; no physical PvP attacks in this release.

-- Worker personal-space protection. Workers require a current Player Detector scan.
-- If the owner is online in this dimension, they also require a GPS fix and hold
-- whenever the owner is within this radius.
C.owner_safety = {
    enabled = true,
    dimension = "minecraft:overworld",
    radius = 48,
    move_buffer = 1,
    scan_max_age = 5
}

C.role_sequence = {
    "WORKER",
    "BUILDER",
    "SUPPLIER",
    "SOLDIER",
    "WORKER",
    "WORKER",
    "BUILDER",
    "SUPPLIER"
}

C.valid_roles = {
    WORKER = true,
    BUILDER = true,
    SUPPLIER = true,
    SOLDIER = true
}

C.worker = {
    width = 6,
    rows = 4,
    max_sector_radius = 4,
    overdrive_sector_radius = 8,
    overdrive_cycle_delay = 1,
    reserve_fuel = 16,
    minimum_start_fuel = 80,
    max_salvage_slots = 10,
    cycle_delay = 3,
    dig_delay = 0.05,
    queen_lease_timeout = 25
}

C.supplier = {
    transfer_interval = 5
}

C.builder = {
    retry_interval = 10
}

C.infection = {
    default_mode = "BIOMASS",
    modes = {
        BIOMASS = true,
        WORLD = true,
        OVERDRIVE = true,
        OFF = true
    },

    -- These are the HIVE's visible black "goo" blocks.
    -- Workers must carry at least one of these items to replace an infection target.
    palette = {
        "hive:hive_biomass",
        "minecraft:black_concrete",
        "minecraft:blackstone",
        "minecraft:polished_blackstone_bricks"
    },

    -- Only known hostile biomass / mycelial / sculk blocks are converted in BIOMASS mode.
    biomass_targets = {
        ["minecraft:mycelium"] = true,
        ["minecraft:sculk"] = true,
        ["minecraft:sculk_vein"] = true,

        ["spore:biomass_block"] = true,
        ["spore:calcified_biomass_block"] = true,
        ["spore:gastric_biomass_block"] = true,
        ["spore:sicken_biomass_block"] = true,
        ["spore:membrane_block"] = true,
        ["spore:rooted_biomass"] = true,
        ["spore:rooted_mycelium"] = true,
        ["spore:freeze_burned_biomass"] = true,

        ["spore:rotten_log"] = true,
        ["spore:rotten_planks"] = true,
        ["spore:rotten_scraps"] = true,
        ["spore:rotten_slab"] = true,
        ["spore:rotten_stair"] = true,

        ["spore:infested_bricks"] = true,
        ["spore:infested_clay"] = true,
        ["spore:infested_cobbled_deepslate"] = true,
        ["spore:infested_cobblestone"] = true,
        ["spore:infested_deepslate"] = true,
        ["spore:infested_dirt"] = true,
        ["spore:infested_end_stone"] = true,
        ["spore:infested_gravel"] = true,
        ["spore:infested_netherrack"] = true,
        ["spore:infested_red_sand"] = true,
        ["spore:infested_sand"] = true,
        ["spore:infested_soul_sand"] = true,
        ["spore:infested_stone"] = true,
        ["spore:infested_stone_bricks"] = true,

        -- Additional Spore 1.21.1 biomass, hazards, infested laboratory blocks,
        -- fungal growths and decayed foliage from the documented block catalogue.
        ["spore:organite"] = true,
        ["spore:growths_big"] = true,
        ["spore:growths_small"] = true,
        ["spore:growth_mycelium"] = true,
        ["spore:mycelium_veins"] = true,
        ["spore:fungal_roots"] = true,
        ["spore:glowshroom"] = true,
        ["spore:fungal_stem_sapling"] = true,
        ["spore:fungal_stem"] = true,
        ["spore:fungal_stem_top"] = true,
        ["spore:hanging_fungal_stem"] = true,
        ["spore:underwater_fungal_stem"] = true,
        ["spore:underwater_fungal_stem_top"] = true,
        ["spore:bloomfung"] = true,
        ["spore:bloomfung2"] = true,
        ["spore:rotten_branch"] = true,
        ["spore:rotten_bush"] = true,
        ["spore:rotten_fern"] = true,
        ["spore:rotten_grass"] = true,
        ["spore:rotten_crops"] = true,
        ["spore:wall_growths_fleshy"] = true,
        ["spore:wall_growths_big"] = true,
        ["spore:wall_growths"] = true,
        ["spore:fungal_clamp"] = true,
        ["spore:overgrown_spawner"] = true,
        ["spore:infested_laboratory_block"] = true,
        ["spore:infested_laboratory_block1"] = true,
        ["spore:infested_laboratory_block2"] = true,
        ["spore:infested_laboratory_block3"] = true
    },

    -- WORLD mode is deliberately opt-in because it irreversibly converts terrain.
    world_targets = {
        ["minecraft:dirt"] = true,
        ["minecraft:grass_block"] = true,
        ["minecraft:coarse_dirt"] = true,
        ["minecraft:rooted_dirt"] = true,
        ["minecraft:podzol"] = true,
        ["minecraft:mycelium"] = true,
        ["minecraft:sand"] = true,
        ["minecraft:red_sand"] = true,
        ["minecraft:gravel"] = true,
        ["minecraft:clay"] = true
    }
}

-- Low vegetation which can safely be cleared as a movement obstruction.
-- These are not counted as HIVE infection conversions.
C.soft_clear_blocks = {
    ["minecraft:short_grass"] = true,
    ["minecraft:fern"] = true,
    ["minecraft:dead_bush"] = true,

    ["regions_unexplored:sandy_grass"] = true,
    ["regions_unexplored:steppe_grass"] = true,
    ["regions_unexplored:medium_grass"] = true,
    ["regions_unexplored:ashen_grass"] = true,
    ["regions_unexplored:frozen_grass"] = true,
    ["regions_unexplored:windswept_grass"] = true,
    ["regions_unexplored:bladed_grass"] = true,
    ["regions_unexplored:grass_sprouts"] = true,
    ["regions_unexplored:mycotoxic_grass"] = true
}

C.fuel_items = {
    ["minecraft:coal"] = true,
    ["minecraft:charcoal"] = true,
    ["minecraft:coal_block"] = true,
    ["minecraft:blaze_rod"] = true
}

C.container_blocks = {
    ["minecraft:chest"] = true,
    ["minecraft:trapped_chest"] = true,
    ["minecraft:barrel"] = true
}

C.floor_priority = C.infection.palette

C.build_priority = {
    "hive:hive_core",
    "hive:hive_carapace",
    "minecraft:black_concrete",
    "minecraft:polished_blackstone_bricks",
    "minecraft:blackstone",
    "minecraft:deepslate_bricks",
    "minecraft:polished_deepslate",
    "minecraft:deepslate_tiles",
    "minecraft:deepslate",
    "minecraft:basalt",
    "minecraft:polished_basalt",
    "minecraft:stone_bricks",
    "minecraft:stone",
    "minecraft:chain"
}

return C
