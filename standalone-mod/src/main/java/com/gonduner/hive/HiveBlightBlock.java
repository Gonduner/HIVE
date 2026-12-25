package com.gonduner.hive;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;

public final class HiveBlightBlock extends Block {
    public HiveBlightBlock(Properties properties) { super(properties); }

    @Override
    public void randomTick(BlockState state, ServerLevel level, BlockPos pos, RandomSource random) {
        HiveGrowth.pulseHostiles(level, pos, 1.5F, 3, 60);
        // Blight is a dedicated anti-Spore front: it damages only Spore-namespace monsters.
        HiveGrowth.pulseSporeHostiles(level, pos, 2.0F, 5, 100);
        HiveGrowth.spread(level, pos, random, HiveConfig.BLIGHT_SPREAD_CHANCE.get(),
                2, HiveMod.HIVE_BLIGHT.get(), true);
    }
}
