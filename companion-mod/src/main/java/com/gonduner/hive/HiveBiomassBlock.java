package com.gonduner.hive;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;

public final class HiveBiomassBlock extends Block {
    public HiveBiomassBlock(Properties properties) {
        super(properties);
    }

    @Override
    public void randomTick(BlockState state, ServerLevel level, BlockPos pos, RandomSource random) {
        // Ordinary biomass has a slow, persistent creep and a weak hostile-mob aura.
        HiveGrowth.pulseHostiles(level, pos, 1.0F, 2, 40);
        HiveGrowth.spread(level, pos, random, 8, 1);
    }
}
