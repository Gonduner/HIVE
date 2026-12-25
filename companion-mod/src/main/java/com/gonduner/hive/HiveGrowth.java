package com.gonduner.hive;

import java.util.ArrayList;
import java.util.List;
import java.util.Set;

import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.world.entity.monster.Monster;
import net.minecraft.world.effect.MobEffectInstance;
import net.minecraft.world.effect.MobEffects;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.phys.AABB;

final class HiveGrowth {
    // Spread pauses near every player, not just the registered owner. This avoids
    // deliberately growing HIVE blocks into a player's immediate personal space.
    static final int PLAYER_SAFE_RADIUS = 24;
    private static volatile boolean growthEnabled = true;

    private static final Set<Block> VANILLA_TARGETS = Set.of(
            Blocks.DIRT,
            Blocks.GRASS_BLOCK,
            Blocks.COARSE_DIRT,
            Blocks.ROOTED_DIRT,
            Blocks.PODZOL,
            Blocks.MYCELIUM,
            Blocks.SAND,
            Blocks.RED_SAND,
            Blocks.GRAVEL,
            Blocks.CLAY,
            Blocks.MOSS_BLOCK,
            Blocks.SCULK,
            Blocks.SCULK_VEIN
    );

    private static final Set<String> SPORE_TARGETS = Set.of(
            "spore:biomass_block",
            "spore:calcified_biomass_block",
            "spore:gastric_biomass_block",
            "spore:sicken_biomass_block",
            "spore:membrane_block",
            "spore:rooted_biomass",
            "spore:rooted_mycelium",
            "spore:freeze_burned_biomass",
            "spore:rotten_log",
            "spore:rotten_planks",
            "spore:rotten_scraps",
            "spore:rotten_slab",
            "spore:rotten_stair",
            "spore:infested_bricks",
            "spore:infested_clay",
            "spore:infested_cobbled_deepslate",
            "spore:infested_cobblestone",
            "spore:infested_deepslate",
            "spore:infested_dirt",
            "spore:infested_end_stone",
            "spore:infested_gravel",
            "spore:infested_netherrack",
            "spore:infested_red_sand",
            "spore:infested_sand",
            "spore:infested_soul_sand",
            "spore:infested_stone",
            "spore:infested_stone_bricks",
            "spore:organite",
            "spore:growths_big",
            "spore:growths_small",
            "spore:growth_mycelium",
            "spore:mycelium_veins",
            "spore:fungal_roots",
            "spore:glowshroom",
            "spore:fungal_stem_sapling",
            "spore:fungal_stem",
            "spore:fungal_stem_top",
            "spore:hanging_fungal_stem",
            "spore:underwater_fungal_stem",
            "spore:underwater_fungal_stem_top",
            "spore:bloomfung",
            "spore:bloomfung2",
            "spore:rotten_branch",
            "spore:rotten_bush",
            "spore:rotten_fern",
            "spore:rotten_grass",
            "spore:rotten_crops",
            "spore:wall_growths_fleshy",
            "spore:wall_growths_big",
            "spore:wall_growths",
            "spore:fungal_clamp"
    );

    private HiveGrowth() {
    }

    static void setGrowthEnabled(boolean enabled) {
        growthEnabled = enabled;
    }

    static boolean isGrowthEnabled() {
        return growthEnabled;
    }

    static void spread(ServerLevel level, BlockPos source, RandomSource random,
                       int chanceDenominator, int maxTargets) {
        if (!growthEnabled) return;
        if (chanceDenominator < 1 || maxTargets < 1) return;
        if (random.nextInt(chanceDenominator) != 0) return;

        if (!isClearOfPlayers(level, source)) return;

        List<Direction> directions = new ArrayList<>(List.of(Direction.values()));
        int attempts = Math.min(maxTargets, directions.size());
        int converted = 0;

        for (int i = 0; i < attempts && converted < maxTargets; i++) {
            Direction direction = directions.remove(random.nextInt(directions.size()));
            BlockPos targetPos = source.relative(direction);

            // Never force-load a neighbouring chunk just to spread infection.
            if (!level.hasChunkAt(targetPos)) continue;

            if (!isClearOfPlayers(level, targetPos)) continue;

            BlockState target = level.getBlockState(targetPos);
            if (level.getBlockEntity(targetPos) != null) continue;
            if (!isInfectionTarget(target)) continue;

            level.setBlockAndUpdate(targetPos, HiveMod.HIVE_BIOMASS.get().defaultBlockState());
            converted++;
        }
    }

    static void pulseHostiles(ServerLevel level, BlockPos source, float damage,
                               int radius, int witherTicks) {
        if (!growthEnabled || damage <= 0.0F || radius < 1) return;

        AABB area = new AABB(source).inflate(radius);
        for (Monster monster : level.getEntitiesOfClass(Monster.class, area)) {
            if (!monster.isAlive() || !monster.isWithinRestriction()) {
                // isWithinRestriction is not used as a permission check; the
                // entity can still be within the effect radius even when false.
            }

            double dx = monster.getX() - (source.getX() + 0.5D);
            double dy = monster.getY() - (source.getY() + 0.5D);
            double dz = monster.getZ() - (source.getZ() + 0.5D);
            if (dx * dx + dy * dy + dz * dz > radius * radius) continue;

            monster.hurt(level.damageSources().magic(), damage);
            if (monster.isAlive()) {
                monster.addEffect(new MobEffectInstance(MobEffects.WITHER, witherTicks, 0));
            }
        }
    }

    private static boolean isClearOfPlayers(ServerLevel level, BlockPos pos) {
        AABB safetyBox = new AABB(pos).inflate(PLAYER_SAFE_RADIUS);
        return level.getEntitiesOfClass(ServerPlayer.class, safetyBox).isEmpty();
    }

    static boolean isInfectionTarget(BlockState state) {
        if (state.isAir() || !state.getFluidState().isEmpty()) return false;
        if (VANILLA_TARGETS.contains(state.getBlock())) return true;

        ResourceLocation id = BuiltInRegistries.BLOCK.getKey(state.getBlock());
        return id != null && SPORE_TARGETS.contains(id.toString());
    }
}
