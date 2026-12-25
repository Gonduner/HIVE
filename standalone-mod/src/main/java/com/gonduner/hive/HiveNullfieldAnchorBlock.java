package com.gonduner.hive;

import net.minecraft.core.BlockPos;
import net.minecraft.network.chat.Component;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.level.Level;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;
import net.neoforged.neoforge.event.level.BlockEvent;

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

    public static void onPlayerBreak(BlockEvent.BreakEvent event) {
        if (!event.getState().is(HiveMod.HIVE_NULLFIELD_ANCHOR.get())) return;
        if (!(event.getPlayer() instanceof ServerPlayer player)
                || !(player.level() instanceof ServerLevel serverLevel)) {
            event.setCanceled(true);
            return;
        }

        HiveWorldState.ProtectionWard ward = HiveWorldState.get(serverLevel)
                .getProtectionWard(serverLevel, event.getPos());
        boolean owner = ward != null && ward.ownerUuid().equals(player.getStringUUID());
        if (!owner && !player.hasPermissions(2)) {
            event.setCanceled(true);
            player.displayClientMessage(Component.literal(
                    ward == null ? "This Nullfield Anchor has no valid owner record; only an operator can remove it."
                            : "Only " + ward.ownerName() + " or a server operator can remove this Nullfield Anchor."), true);
        }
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
