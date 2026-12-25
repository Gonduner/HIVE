package com.gonduner.hive;

import net.minecraft.core.BlockPos;
import net.minecraft.network.chat.Component;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.InteractionResult;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.level.Level;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;

/** A player-owned anchor protecting a 3x3 square of chunks from HIVE changes. */
public final class HiveNullfieldAnchorBlock extends Block {
    public HiveNullfieldAnchorBlock(Properties properties) {
        super(properties);
    }

    @Override
    public void setPlacedBy(Level level, BlockPos pos, BlockState state,
                            LivingEntity placer, ItemStack stack) {
        super.setPlacedBy(level, pos, state, placer, stack);
        if (level.isClientSide || !(level instanceof ServerLevel serverLevel)
                || !(placer instanceof ServerPlayer player)) return;

        if (!HiveWorldState.get(serverLevel).registerProtectionWard(serverLevel, pos, player)) {
            serverLevel.destroyBlock(pos, true);
            player.sendSystemMessage(Component.literal(
                    "HIVE Nullfield Anchor was returned: the world protection-anchor limit has been reached."));
            return;
        }
        player.sendSystemMessage(Component.literal(
                "Nullfield online. This anchor protects a 3x3 chunk area centred on its chunk."));
    }

    @Override
    public InteractionResult useWithoutItem(BlockState state, Level level, BlockPos pos, Player player) {
        if (level.isClientSide) return InteractionResult.SUCCESS;
        if (!(level instanceof ServerLevel serverLevel) || !(player instanceof ServerPlayer serverPlayer)) {
            return InteractionResult.PASS;
        }

        HiveWorldState worldState = HiveWorldState.get(serverLevel);
        HiveWorldState.ProtectionWard ward = worldState.getProtectionWard(serverLevel, pos);
        if (ward == null) {
            if (worldState.registerProtectionWard(serverLevel, pos, serverPlayer)) {
                serverPlayer.sendSystemMessage(Component.literal(
                        "Nullfield claimed. The surrounding 3x3 chunk area is now protected from HIVE."));
            } else {
                serverPlayer.sendSystemMessage(Component.literal(
                        "This Nullfield could not be claimed. The protection-anchor limit may have been reached."));
            }
        } else if (ward.ownerUuid().equals(serverPlayer.getStringUUID())
                || serverPlayer.hasPermissions(2)) {
            serverPlayer.sendSystemMessage(Component.literal(
                    "Nullfield active. Owner: " + ward.ownerName() + ". Coverage: 3x3 chunks (48x48 blocks)."));
        } else {
            serverPlayer.sendSystemMessage(Component.literal(
                    "This Nullfield belongs to " + ward.ownerName() + "."));
        }
        return InteractionResult.sidedSuccess(level.isClientSide);
    }

    @Override
    public void onRemove(BlockState state, Level level, BlockPos pos,
                         BlockState newState, boolean isMoving) {
        if (!level.isClientSide && state.getBlock() != newState.getBlock()
                && level instanceof ServerLevel serverLevel) {
            HiveWorldState.get(serverLevel).removeProtectionWard(serverLevel, pos);
        }
        super.onRemove(state, level, pos, newState, isMoving);
    }
}
