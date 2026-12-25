package com.gonduner.hive;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;

public final class HiveCoreBlock extends Block {
    public HiveCoreBlock(Properties properties) {
        super(properties);
    }

    @Override
    public void randomTick(BlockState state, ServerLevel level, BlockPos pos, RandomSource random) {
        // A core is a growth anchor: it rolls more often, spreads faster,
        // and projects a stronger corruption field against hostile monsters.
        HiveGrowth.pulseHostiles(level, pos, 2.0F, 4, 80);
        HiveGrowth.spread(level, pos, random, 3, 2);
    }
}
