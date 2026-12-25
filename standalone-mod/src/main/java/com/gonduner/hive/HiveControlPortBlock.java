package com.gonduner.hive;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.Level;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;

public final class HiveControlPortBlock extends Block {
    public HiveControlPortBlock(Properties properties) { super(properties); }

    private static void syncPower(Level level, BlockPos pos) {
        if (level instanceof ServerLevel serverLevel && !level.isClientSide()) {
            // Port signal is a separate persistent stop source. An unpowered port
            // must not silently clear an operator's /hive growth pause.
            HiveWorldState.get(serverLevel).setControlPortPower(serverLevel, pos, level.hasNeighborSignal(pos));
        }
    }

    @Override
    public void onPlace(BlockState state, Level level, BlockPos pos,
                        BlockState oldState, boolean isMoving) {
        super.onPlace(state, level, pos, oldState, isMoving);
        if (!level.isClientSide()) {
            syncPower(level, pos);
            level.scheduleTick(pos, this, 10);
        }
    }

    @Override
    public void neighborChanged(BlockState state, Level level, BlockPos pos,
                                Block sourceBlock, BlockPos sourcePos, boolean isMoving) {
        super.neighborChanged(state, level, pos, sourceBlock, sourcePos, isMoving);
        syncPower(level, pos);
    }

    @Override
    public void tick(BlockState state, ServerLevel level, BlockPos pos, RandomSource random) {
        syncPower(level, pos);
        level.scheduleTick(pos, this, 10);
    }

    @Override
    public void onRemove(BlockState state, Level level, BlockPos pos,
                         BlockState newState, boolean isMoving) {
        if (!level.isClientSide && state.getBlock() != newState.getBlock()
                && level instanceof ServerLevel serverLevel) {
            HiveWorldState.get(serverLevel).removeControlPort(serverLevel, pos);
        }
        super.onRemove(state, level, pos, newState, isMoving);
    }
}
