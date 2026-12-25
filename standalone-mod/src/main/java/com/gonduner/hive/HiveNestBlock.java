package com.gonduner.hive;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.phys.AABB;

public final class HiveNestBlock extends Block {
    public HiveNestBlock(Properties properties) { super(properties); }

    @Override
    public void randomTick(BlockState state, ServerLevel level, BlockPos pos, RandomSource random) {
        if (!HiveGrowth.isGrowthEnabled(level)) return;

        HiveGrowth.growNestStructure(level, pos, random);
        if (random.nextInt(5) == 0) HiveGrowth.growCable(level, pos, random);

        if (random.nextInt(HiveConfig.NEST_SPAWN_CHANCE.get()) != 0) return;
        if (!HiveGrowth.isClearOfPlayers(level, pos, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;

        AABB territory = new AABB(pos).inflate(20.0D);
        if (level.getEntitiesOfClass(HiveCrawlerEntity.class, territory).size()
                >= HiveConfig.MAX_ORGANISMS_PER_NEST.get()) return;

        BlockPos spawnPos = pos.above();
        if (!level.hasChunkAt(spawnPos) || !level.getBlockState(spawnPos).isAir()
                || !level.getFluidState(spawnPos).isEmpty()) return;

        HiveCrawlerEntity organism;
        if (random.nextInt(HiveConfig.SIEGEBREAKER_CHANCE.get()) == 0) {
            organism = HiveEntities.HIVE_SIEGEBREAKER.get().create(level);
        } else if (random.nextInt(HiveConfig.REAPER_CHANCE.get()) == 0) {
            organism = HiveEntities.HIVE_REAPER.get().create(level);
        } else if (random.nextInt(HiveConfig.BRUTE_CHANCE.get()) == 0) {
            organism = HiveEntities.HIVE_BRUTE.get().create(level);
        } else {
            organism = HiveEntities.HIVE_CRAWLER.get().create(level);
        }
        if (organism == null) return;
        organism.moveTo(spawnPos.getX() + 0.5D, spawnPos.getY(), spawnPos.getZ() + 0.5D,
                random.nextFloat() * 360.0F, 0.0F);
        organism.restrictTo(pos, 24);
        level.addFreshEntity(organism);
    }
}
