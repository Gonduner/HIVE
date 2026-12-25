package com.gonduner.hive;

import java.util.function.Supplier;

import net.minecraft.core.registries.Registries;
import net.minecraft.world.entity.EntityType;
import net.minecraft.world.entity.MobCategory;
import net.neoforged.neoforge.registries.DeferredRegister;

public final class HiveEntities {
    public static final DeferredRegister<EntityType<?>> ENTITY_TYPES =
            DeferredRegister.create(Registries.ENTITY_TYPE, HiveMod.MOD_ID);

    public static final Supplier<EntityType<HiveCrawlerEntity>> HIVE_CRAWLER =
            ENTITY_TYPES.register("hive_crawler", () ->
                    EntityType.Builder.of(HiveCrawlerEntity::new, MobCategory.MONSTER)
                            .sized(0.82F, 0.58F)
                            .clientTrackingRange(8)
                            .build("hive:hive_crawler"));

    public static final Supplier<EntityType<HiveBruteEntity>> HIVE_BRUTE =
            ENTITY_TYPES.register("hive_brute", () ->
                    EntityType.Builder.of(HiveBruteEntity::new, MobCategory.MONSTER)
                            .sized(1.10F, 1.05F)
                            .clientTrackingRange(10)
                            .build("hive:hive_brute"));

    public static final Supplier<EntityType<HiveReaperEntity>> HIVE_REAPER =
            ENTITY_TYPES.register("hive_reaper", () ->
                    EntityType.Builder.of(HiveReaperEntity::new, MobCategory.MONSTER)
                            .sized(0.90F, 0.62F)
                            .clientTrackingRange(10)
                            .build("hive:hive_reaper"));

    public static final Supplier<EntityType<HiveSiegebreakerEntity>> HIVE_SIEGEBREAKER =
            ENTITY_TYPES.register("hive_siegebreaker", () ->
                    EntityType.Builder.of(HiveSiegebreakerEntity::new, MobCategory.MONSTER)
                            .sized(1.30F, 1.35F)
                            .clientTrackingRange(12)
                            .build("hive:hive_siegebreaker"));

    private HiveEntities() {
    }
}
