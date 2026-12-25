package com.gonduner.hive;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;

/** A dense mineral-infiltration strain that replaces common stone, never ores. */
public final class HiveVeinBlock extends Block {
    public HiveVeinBlock(Properties properties) { super(properties); }

    @Override
    public void randomTick(BlockState state, ServerLevel level, BlockPos pos, RandomSource random) {
        HiveGrowth.pulseHostiles(level, pos, 0.5F, 2, 30);
        HiveGrowth.spreadVein(level, pos, random);
        if (random.nextInt(4) == 0) HiveGrowth.growCable(level, pos, random);
    }
}
