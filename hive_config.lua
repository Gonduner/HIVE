-- HIVE CONFIGURATION
-- Phase 2.1: faster patrol, low-vegetation clearing, and inventory-aware docking.

local C = {}

C.protocol = "HIVE_ORGANISM_V3"
C.version = 2
C.heartbeat_interval = 2
C.offline_timeout = 20

C.role_sequence = {
    "WORKER",
    "BUILDER",
    "SUPPLIER",
    "WORKER",
    "WORKER",
    "BUILDER",
    "SUPPLIER",
    "WORKER"
}

C.worker = {
    width = 6,
    rows = 4,
    max_width = 32,
    max_rows = 32,
    growth_step = 2,
    minimum_start_fuel = 80,
    reserve_fuel = 16,
    max_salvage_slots = 10,
    cycle_delay = 3,
    dig_delay = 0.05
}

C.supplier = {
    transfer_interval = 3
}

-- Infection blocks: only these exact blocks count as biomass purging.
C.purge_blocks = {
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
    ["spore:infested_stone_bricks"] = true
}

-- Harmless low vegetation that may be cleared to keep a patrol route open.
-- These are NOT counted as Spore biomass.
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

C.floor_priority = {
    "minecraft:polished_blackstone_bricks",
    "minecraft:blackstone",
    "minecraft:deepslate_bricks",
    "minecraft:polished_deepslate",
    "minecraft:deepslate_tiles",
    "minecraft:deepslate",
    "minecraft:basalt",
    "minecraft:polished_basalt",
    "minecraft:stone_bricks",
    "minecraft:stone"
}

C.build_priority = {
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
    "minecraft:bricks",
    "spore:biomass_block",
    "spore:rooted_biomass",
    "spore:rooted_mycelium"
}

return C
