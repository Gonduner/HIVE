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

    private HiveEntities() {
    }
}
