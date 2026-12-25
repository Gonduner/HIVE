package com.gonduner.hive;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;

public final class HiveBiomassBlock extends Block {
    public HiveBiomassBlock(Properties properties) { super(properties); }

    @Override
    public void randomTick(BlockState state, ServerLevel level, BlockPos pos, RandomSource random) {
        HiveGrowth.pulseHostiles(level, pos, 1.0F, 2, 40);
        HiveGrowth.spread(level, pos, random, HiveConfig.BIOMASS_SPREAD_CHANCE.get(),
                1, HiveMod.HIVE_BIOMASS.get(), false);
        if (random.nextInt(5) == 0) HiveGrowth.growCable(level, pos, random);
    }
}
