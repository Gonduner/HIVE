package com.gonduner.hive;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;

/** A defensive growth node that attacks monsters and Spore mobs, never players. */
public final class HiveBastionBlock extends Block {
    public HiveBastionBlock(Properties properties) { super(properties); }

    @Override
    public void randomTick(BlockState state, ServerLevel level, BlockPos pos, RandomSource random) {
        if (!HiveGrowth.isGrowthEnabled(level)
                || !HiveGrowth.isClearOfPlayers(level, pos, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;

        HiveGrowth.pulseHostiles(level, pos, 1.0F, 4, 60);
        HiveGrowth.pulseSporeHostiles(level, pos, 3.0F, 7, 100);
        HiveGrowth.growNestStructure(level, pos, random);
        if (random.nextInt(4) == 0) HiveGrowth.growCable(level, pos, random);
    }
}
