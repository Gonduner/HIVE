package com.gonduner.hive;

import java.util.ArrayList;
import java.util.List;
import java.util.Set;

import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.util.RandomSource;
import net.minecraft.world.effect.MobEffectInstance;
import net.minecraft.world.effect.MobEffects;
import net.minecraft.world.entity.monster.Monster;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.phys.AABB;

final class HiveGrowth {
    static final int PLAYER_SAFE_RADIUS = 24;

    private static final Set<Block> NATURAL_TARGETS = Set.of(
            Blocks.DIRT, Blocks.GRASS_BLOCK, Blocks.COARSE_DIRT, Blocks.ROOTED_DIRT,
            Blocks.PODZOL, Blocks.MYCELIUM, Blocks.SAND, Blocks.RED_SAND,
            Blocks.GRAVEL, Blocks.CLAY, Blocks.MOSS_BLOCK, Blocks.SCULK,
            Blocks.SCULK_VEIN, Blocks.SOUL_SAND, Blocks.SOUL_SOIL
    );

    private static final Set<String> SPORE_TARGETS = Set.of(
            "spore:biomass_block", "spore:calcified_biomass_block",
            "spore:gastric_biomass_block", "spore:sicken_biomass_block",
            "spore:membrane_block", "spore:rooted_biomass", "spore:rooted_mycelium",
            "spore:freeze_burned_biomass", "spore:rotten_log", "spore:rotten_planks",
            "spore:rotten_scraps", "spore:rotten_slab", "spore:rotten_stair",
            "spore:infested_bricks", "spore:infested_clay",
            "spore:infested_cobbled_deepslate", "spore:infested_cobblestone",
            "spore:infested_deepslate", "spore:infested_dirt", "spore:infested_end_stone",
            "spore:infested_gravel", "spore:infested_netherrack",
            "spore:infested_red_sand", "spore:infested_sand",
            "spore:infested_soul_sand", "spore:infested_stone",
            "spore:infested_stone_bricks", "spore:organite", "spore:growths_big",
            "spore:growths_small", "spore:growth_mycelium", "spore:mycelium_veins",
            "spore:fungal_roots", "spore:glowshroom", "spore:fungal_stem_sapling",
            "spore:fungal_stem", "spore:fungal_stem_top", "spore:hanging_fungal_stem",
            "spore:underwater_fungal_stem", "spore:underwater_fungal_stem_top",
            "spore:bloomfung", "spore:bloomfung2", "spore:rotten_branch",
            "spore:rotten_bush", "spore:rotten_fern", "spore:rotten_grass",
            "spore:rotten_crops", "spore:wall_growths_fleshy", "spore:wall_growths_big",
            "spore:wall_growths", "spore:fungal_clamp", "spore:overgrown_spawner",
            "spore:infested_laboratory_block", "spore:infested_laboratory_block1",
            "spore:infested_laboratory_block2", "spore:infested_laboratory_block3"
    );

    private HiveGrowth() {
    }

    static boolean isGrowthEnabled(ServerLevel level) {
        return !HiveWorldState.get(level).isGrowthPaused();
    }

    static void setGrowthEnabled(ServerLevel level, boolean enabled) {
        HiveWorldState.get(level).setGrowthPaused(!enabled);
    }

    static boolean isClearOfPlayers(ServerLevel level, BlockPos pos, int radius) {
        AABB safetyBox = new AABB(pos).inflate(radius);
        return level.getEntitiesOfClass(ServerPlayer.class, safetyBox).isEmpty();
    }

    static void spread(ServerLevel level, BlockPos source, RandomSource random,
                       int chanceDenominator, int maxTargets, Block resultBlock, boolean sporeOnly) {
        if (!isGrowthEnabled(level) || chanceDenominator < 1 || maxTargets < 1) return;
        if (random.nextInt(chanceDenominator) != 0) return;
        if (!isClearOfPlayers(level, source, PLAYER_SAFE_RADIUS)) return;

        List<Direction> directions = new ArrayList<>(List.of(Direction.values()));
        int attempts = Math.min(maxTargets, directions.size());
        int converted = 0;

        for (int i = 0; i < attempts && converted < maxTargets; i++) {
            Direction direction = directions.remove(random.nextInt(directions.size()));
            BlockPos targetPos = source.relative(direction);
            if (!level.hasChunkAt(targetPos)) continue;
            if (!isClearOfPlayers(level, targetPos, PLAYER_SAFE_RADIUS)) continue;

            BlockState target = level.getBlockState(targetPos);
            if (level.getBlockEntity(targetPos) != null) continue;
            if (!isInfectionTarget(target, sporeOnly)) continue;

            level.setBlockAndUpdate(targetPos, resultBlock.defaultBlockState());
            HiveWorldState.get(level).recordChunk(level, targetPos);
            converted++;
        }
    }

    private static boolean isInfectionTarget(BlockState state, boolean sporeOnly) {
        if (state.isAir() || !state.getFluidState().isEmpty()) return false;
        if (!sporeOnly && NATURAL_TARGETS.contains(state.getBlock())) return true;
        ResourceLocation id = BuiltInRegistries.BLOCK.getKey(state.getBlock());
        return id != null && SPORE_TARGETS.contains(id.toString());
    }

    static void growCable(ServerLevel level, BlockPos source, RandomSource random) {
        if (!isGrowthEnabled(level) || random.nextInt(7) != 0) return;
        if (!isClearOfPlayers(level, source, PLAYER_SAFE_RADIUS)) return;

        List<Direction> directions = new ArrayList<>(List.of(Direction.values()));
        Direction direction = directions.get(random.nextInt(directions.size()));
        BlockPos targetPos = source.relative(direction);
        if (!level.hasChunkAt(targetPos) || !isClearOfPlayers(level, targetPos, PLAYER_SAFE_RADIUS)) return;
        if (!level.getBlockState(targetPos).isAir() || !level.getFluidState(targetPos).isEmpty()) return;
        if (level.getBlockEntity(targetPos) != null) return;

        boolean attachedToSurface = false;
        for (Direction side : Direction.values()) {
            BlockPos neighbourPos = targetPos.relative(side);
            if (neighbourPos.equals(source) || !level.hasChunkAt(neighbourPos)) continue;
            if (level.getBlockState(neighbourPos).blocksMotion()) {
                attachedToSurface = true;
                break;
            }
        }

        if (attachedToSurface) {
            level.setBlockAndUpdate(targetPos, HiveMod.HIVE_CABLE.get().defaultBlockState());
            HiveWorldState.get(level).recordChunk(level, targetPos);
        }
    }

    static void growNestStructure(ServerLevel level, BlockPos source, RandomSource random) {
        if (!isGrowthEnabled(level) || random.nextInt(18) != 0) return;
        if (!isClearOfPlayers(level, source, PLAYER_SAFE_RADIUS)) return;

        Direction[] horizontal = {Direction.NORTH, Direction.SOUTH, Direction.EAST, Direction.WEST};
        Direction direction = horizontal[random.nextInt(horizontal.length)];
        BlockPos targetPos = source.relative(direction);
        BlockPos supportPos = targetPos.below();

        if (!level.hasChunkAt(targetPos) || !level.hasChunkAt(supportPos)) return;
        if (!isClearOfPlayers(level, targetPos, PLAYER_SAFE_RADIUS)) return;
        if (!level.getBlockState(targetPos).isAir() || !level.getFluidState(targetPos).isEmpty()) return;
        if (!level.getBlockState(supportPos).blocksMotion() || level.getBlockEntity(targetPos) != null) return;

        level.setBlockAndUpdate(targetPos, HiveMod.HIVE_CARAPACE.get().defaultBlockState());
        HiveWorldState.get(level).recordChunk(level, targetPos);
    }

    static void trySeedNest(ServerLevel level, BlockPos source, RandomSource random) {
        if (!isGrowthEnabled(level) || random.nextInt(96) != 0) return;
        BlockPos nestPos = source.above();
        if (!level.hasChunkAt(nestPos) || !isClearOfPlayers(level, source, PLAYER_SAFE_RADIUS)
                || !isClearOfPlayers(level, nestPos, PLAYER_SAFE_RADIUS)) return;
        if (!level.getBlockState(nestPos).isAir() || !level.getFluidState(nestPos).isEmpty()
                || level.getBlockEntity(nestPos) != null) return;

        level.setBlockAndUpdate(nestPos, HiveMod.HIVE_NEST.get().defaultBlockState());
        HiveWorldState.get(level).recordChunk(level, nestPos);
    }

    static void pulseHostiles(ServerLevel level, BlockPos source, float damage,
                              int radius, int witherTicks) {
        if (!isGrowthEnabled(level) || damage <= 0.0F || radius < 1) return;
        AABB area = new AABB(source).inflate(radius);
        for (Monster monster : level.getEntitiesOfClass(Monster.class, area)) {
            if (!monster.isAlive() || monster instanceof HiveCrawlerEntity) continue;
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
}
