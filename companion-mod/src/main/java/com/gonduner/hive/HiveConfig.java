package com.gonduner.hive;

import net.neoforged.neoforge.common.ModConfigSpec;

public final class HiveConfig {
    private static final ModConfigSpec.Builder BUILDER = new ModConfigSpec.Builder();

    public static final ModConfigSpec.IntValue PLAYER_SAFE_RADIUS =
            BUILDER.comment("Radius around players in which new natural growth and nest spawning are blocked.")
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
    public static final ModConfigSpec.IntValue BRUTE_CHANCE =
            BUILDER.comment("One Brute for this many successful Nest spawn rolls; remaining spawns are Crawlers.")
                    .defineInRange("bruteChance", 9, 1, 100);

    public static final ModConfigSpec.IntValue MAX_ORGANISMS_PER_NEST =
            BUILDER.comment("Maximum living Crawlers and Brutes inside one Nest's local population area.")
                    .defineInRange("maxOrganismsPerNest", 3, 1, 20);
    public static final ModConfigSpec.IntValue MAX_TRACKED_CHUNKS =
            BUILDER.comment("Maximum distinct chunk coordinates stored in the persistent HIVE territory record.")
                    .defineInRange("maxTrackedChunks", 10000, 100, 100000);

    public static final ModConfigSpec SPEC = BUILDER.build();

    private HiveConfig() {
    }
}
