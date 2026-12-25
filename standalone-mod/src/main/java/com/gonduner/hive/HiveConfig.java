package com.gonduner.hive;

import net.neoforged.neoforge.common.ModConfigSpec;

public final class HiveConfig {
    private static final ModConfigSpec.Builder BUILDER = new ModConfigSpec.Builder();

    public static final ModConfigSpec.BooleanValue NATURAL_SEEDING_ENABLED =
            BUILDER.comment("Allow HIVE to seed itself in eligible terrain around active players.")
                    .define("naturalWorldSeeding", true);

    public static final ModConfigSpec.IntValue WORLD_SEED_INTERVAL_TICKS =
            BUILDER.comment("Ticks between world-seeding passes. 2400 ticks is about two minutes.")
                    .defineInRange("worldSeedIntervalTicks", 2400, 200, 72000);
    public static final ModConfigSpec.IntValue WORLD_SEED_MIN_RADIUS =
            BUILDER.comment("Minimum distance from players at which a new HIVE seed may appear.")
                    .defineInRange("worldSeedMinRadius", 32, 24, 256);
    public static final ModConfigSpec.IntValue WORLD_SEED_MAX_RADIUS =
            BUILDER.comment("Maximum distance from players at which a new HIVE seed may appear.")
                    .defineInRange("worldSeedMaxRadius", 64, 24, 512);
    public static final ModConfigSpec.IntValue WORLD_SEEDS_PER_CYCLE =
            BUILDER.comment("Maximum new natural infection seeds per dimension per seeding pass.")
                    .defineInRange("worldSeedsPerCycle", 1, 1, 8);
    public static final ModConfigSpec.IntValue WORLD_CORE_SEED_CHANCE =
            BUILDER.comment("One Core for this many natural seed placements; remaining seeds are Biomass.")
                    .defineInRange("worldCoreSeedChance", 12, 2, 100);

    public static final ModConfigSpec.IntValue SIEGE_SEED_RADIUS =
            BUILDER.comment("Radius used to recognise a nearby Spore biomass front when selecting an autonomous seed site.")
                    .defineInRange("siegeSeedRadius", 8, 2, 24);

    public static final ModConfigSpec.IntValue CORE_SIEGE_RADIUS =
            BUILDER.comment("Radius around each HIVE Core in which it searches for eligible Spore biomass to assimilate.")
                    .defineInRange("coreSiegeRadius", 12, 2, 32);
    public static final ModConfigSpec.IntValue CORE_SIEGE_SAMPLES =
            BUILDER.comment("Bounded block samples per Core siege pulse; higher values find more targets but cost more server time.")
                    .defineInRange("coreSiegeSamples", 24, 4, 64);
    public static final ModConfigSpec.IntValue CORE_SIEGE_CHANCE =
            BUILDER.comment("One siege pulse per this many Core random ticks.")
                    .defineInRange("coreSiegeChance", 3, 1, 100);

    public static final ModConfigSpec.IntValue COLONY_SIEGE_INTERVAL_TICKS =
            BUILDER.comment("Ticks between HIVE colony-dome assimilation pulses.")
                    .defineInRange("colonySiegeIntervalTicks", 40, 20, 200);
    public static final ModConfigSpec.IntValue COLONY_DOME_SAMPLES =
            BUILDER.comment("Bounded shell-position samples per active Proto Hivemind or reclaimed colony.")
                    .defineInRange("colonyDomeSamples", 256, 32, 1024);
    public static final ModConfigSpec.IntValue COLONY_DOME_CONVERSIONS =
            BUILDER.comment("Maximum Spore dome blocks replaced by HIVE carapace per assimilation pulse.")
                    .defineInRange("colonyDomeConversions", 6, 1, 32);
    public static final ModConfigSpec.IntValue COLONY_REPLACEMENT_PLAYER_BUFFER =
            BUILDER.comment("Minimum distance from any player for one-for-one replacement of documented Spore dome/remnant blocks. Does not allow new HIVE blocks near players.")
                    .defineInRange("colonyReplacementPlayerBuffer", 8, 4, 24);

    public static final ModConfigSpec.IntValue PLAYER_SAFE_RADIUS =
            BUILDER.comment("Radius around any player in which new natural growth and infection seeding are blocked.")
                    .defineInRange("playerSafeRadius", 24, 4, 128);

    public static final ModConfigSpec.IntValue BIOMASS_SPREAD_CHANCE =
            BUILDER.comment("One successful spread roll per this many random ticks received by Biomass.")
                    .defineInRange("biomassSpreadChance", 8, 1, 200);
    public static final ModConfigSpec.IntValue CORE_SPREAD_CHANCE =
            BUILDER.comment("One successful spread roll per this many random ticks received by a Core.")
                    .defineInRange("coreSpreadChance", 3, 1, 200);
    public static final ModConfigSpec.IntValue BLIGHT_SPREAD_CHANCE =
            BUILDER.comment("One successful Spore-only spread roll per this many random ticks received by Blight.")
                    .defineInRange("blightSpreadChance", 4, 1, 200);
    public static final ModConfigSpec.IntValue VEIN_SPREAD_CHANCE =
            BUILDER.comment("One successful stone-conversion roll per this many random ticks received by a Vein.")
                    .defineInRange("veinSpreadChance", 5, 1, 200);
    public static final ModConfigSpec.IntValue CABLE_SPREAD_CHANCE =
            BUILDER.comment("One successful surface-tendril roll per this many attempts.")
                    .defineInRange("cableSpreadChance", 7, 1, 200);

    public static final ModConfigSpec.IntValue NEST_BUD_CHANCE =
            BUILDER.comment("One brood-nest bud roll per this many random ticks received by a Core.")
                    .defineInRange("nestBudChance", 96, 1, 10000);
    public static final ModConfigSpec.IntValue NEST_SPAWN_CHANCE =
            BUILDER.comment("One organism-spawn roll per this many random ticks received by a Nest.")
                    .defineInRange("nestSpawnChance", 12, 1, 1000);
    public static final ModConfigSpec.IntValue NEST_STRUCTURE_CHANCE =
            BUILDER.comment("One carapace-rib growth roll per this many random ticks received by a Nest.")
                    .defineInRange("nestStructureChance", 18, 1, 1000);
    public static final ModConfigSpec.IntValue REAPER_CHANCE =
            BUILDER.comment("One Reaper for this many successful Nest spawn rolls; Reapers specialise in hunting Spore monsters.")
                    .defineInRange("reaperChance", 5, 1, 100);
    public static final ModConfigSpec.IntValue SIEGEBREAKER_CHANCE =
            BUILDER.comment("One heavy Siege Breaker for this many successful Nest spawn rolls.")
                    .defineInRange("siegebreakerChance", 12, 1, 100);
    public static final ModConfigSpec.IntValue BRUTE_CHANCE =
            BUILDER.comment("One Brute for this many successful Nest spawn rolls; remaining spawns are Crawlers.")
                    .defineInRange("bruteChance", 9, 1, 100);
    public static final ModConfigSpec.IntValue MAX_ORGANISMS_PER_NEST =
            BUILDER.comment("Maximum living Crawlers and Brutes inside one Nest's local population area.")
                    .defineInRange("maxOrganismsPerNest", 3, 1, 20);

    public static final ModConfigSpec.IntValue MAX_ORGANISMS_PER_COLONY =
            BUILDER.comment("Maximum living HIVE organisms in one 128-block Nest colony control radius.")
                    .defineInRange("maxOrganismsPerColony", 18, 3, 128);

    public static final ModConfigSpec.IntValue MAX_PROTECTION_WARDS =
            BUILDER.comment("Maximum number of Nullfield protection anchors recorded in one world.")
                    .defineInRange("maxProtectionWards", 256, 1, 2048);

    public static final ModConfigSpec.IntValue MAX_TRACKED_CHUNKS =
            BUILDER.comment("Maximum distinct infected chunk coordinates stored in the persistent territory record.")
                    .defineInRange("maxTrackedChunks", 10000, 100, 100000);
    public static final ModConfigSpec.IntValue MAX_SEEDED_CHUNKS =
            BUILDER.comment("Maximum chunk coordinates remembered as already checked for a natural infection seed.")
                    .defineInRange("maxSeededChunks", 10000, 100, 100000);

    public static final ModConfigSpec SPEC = BUILDER.build();

    private HiveConfig() {
    }
}
