package com.gonduner.hive;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;

/** A slowly extending vertical sensor/spine grown from HIVE Cores. */
public final class HiveSpireBlock extends Block {
    public HiveSpireBlock(Properties properties) { super(properties); }

    @Override
    public void randomTick(BlockState state, ServerLevel level, BlockPos pos, RandomSource random) {
        HiveGrowth.growSpire(level, pos, random);
    }
}
