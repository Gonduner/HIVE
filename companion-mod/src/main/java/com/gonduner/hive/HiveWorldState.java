package com.gonduner.hive;

import net.minecraft.server.MinecraftServer;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.nbt.CompoundTag;
import net.minecraft.core.HolderLookup;
import net.minecraft.util.datafix.DataFixTypes;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.level.saveddata.SavedData;

/**
 * Small, overworld-owned persistent state shared by all HIVE dimensions.
 * The Queen's CC:Tweaked UUID whitelist remains separate; this is the
 * companion-mod whitelist used by native HIVE creatures.
 */
public final class HiveWorldState extends SavedData {
    private static final String DATA_NAME = "hive_world_state";
    private static final Factory<HiveWorldState> FACTORY =
            new Factory<>(HiveWorldState::new, HiveWorldState::load, DataFixTypes.LEVEL);

    private boolean growthPaused;
    private String ownerUuid = "";

    public static HiveWorldState get(MinecraftServer server) {
        return server.overworld().getDataStorage().computeIfAbsent(FACTORY, DATA_NAME);
    }

    public static HiveWorldState get(ServerLevel level) {
        return get(level.getServer());
    }

    public static HiveWorldState load(CompoundTag tag, HolderLookup.Provider registries) {
        HiveWorldState state = new HiveWorldState();
        state.growthPaused = tag.getBoolean("GrowthPaused");
        state.ownerUuid = tag.getString("OwnerUUID");
        return state;
    }

    @Override
    public CompoundTag save(CompoundTag tag, HolderLookup.Provider registries) {
        tag.putBoolean("GrowthPaused", growthPaused);
        tag.putString("OwnerUUID", ownerUuid);
        return tag;
    }

    public boolean isGrowthPaused() {
        return growthPaused;
    }

    public void setGrowthPaused(boolean paused) {
        if (growthPaused != paused) {
            growthPaused = paused;
            setDirty();
        }
    }

    public String getOwnerUuid() {
        return ownerUuid;
    }

    public void setOwnerUuid(String uuid) {
        String next = uuid == null ? "" : uuid;
        if (!ownerUuid.equals(next)) {
            ownerUuid = next;
            setDirty();
        }
    }

    /**
     * Fail-safe rule: until an operator has explicitly registered the owner,
     * native HIVE creatures treat every player as protected.
     */
    public boolean isProtected(ServerPlayer player) {
        return ownerUuid.isBlank() || ownerUuid.equals(player.getStringUUID());
    }

    public static boolean isProtected(Player player) {
        if (!(player instanceof ServerPlayer serverPlayer)) return true;
        return get(serverPlayer.serverLevel()).isProtected(serverPlayer);
    }

    public static boolean isHostilePlayer(LivingEntity entity) {
        if (!(entity instanceof Player player) || !(player instanceof ServerPlayer serverPlayer)) return false;
        HiveWorldState state = get(serverPlayer.serverLevel());
        return !state.ownerUuid.isBlank() && !state.isProtected(serverPlayer);
    }
}
