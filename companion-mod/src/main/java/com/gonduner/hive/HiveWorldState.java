package com.gonduner.hive;

import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.TreeSet;

import net.minecraft.core.BlockPos;
import net.minecraft.core.HolderLookup;
import net.minecraft.nbt.CompoundTag;
import net.minecraft.nbt.ListTag;
import net.minecraft.nbt.StringTag;
import net.minecraft.nbt.Tag;
import net.minecraft.server.MinecraftServer;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.util.datafix.DataFixTypes;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.level.saveddata.SavedData;

public final class HiveWorldState extends SavedData {
    private static final String DATA_NAME = "hive_world_state";
    private static final Factory<HiveWorldState> FACTORY =
            new Factory<>(HiveWorldState::new, HiveWorldState::load, DataFixTypes.LEVEL);

    private boolean growthPaused;
    private boolean redstoneStop;
    private String ownerUuid = "";
    private final Set<String> infectedChunks = new TreeSet<>();

    public static HiveWorldState get(MinecraftServer server) {
        return server.overworld().getDataStorage().computeIfAbsent(FACTORY, DATA_NAME);
    }

    public static HiveWorldState get(ServerLevel level) {
        return get(level.getServer());
    }

    public static HiveWorldState load(CompoundTag tag, HolderLookup.Provider registries) {
        HiveWorldState state = new HiveWorldState();
        state.growthPaused = tag.getBoolean("GrowthPaused");
        state.redstoneStop = tag.getBoolean("RedstoneStop");
        state.ownerUuid = tag.getString("OwnerUUID");
        ListTag chunks = tag.getList("InfectedChunks", Tag.TAG_STRING);
        for (Tag entry : chunks) {
            if (entry instanceof StringTag stringTag) state.infectedChunks.add(stringTag.getAsString());
        }
        return state;
    }

    @Override
    public CompoundTag save(CompoundTag tag, HolderLookup.Provider registries) {
        tag.putBoolean("GrowthPaused", growthPaused);
        tag.putBoolean("RedstoneStop", redstoneStop);
        tag.putString("OwnerUUID", ownerUuid);
        ListTag chunks = new ListTag();
        for (String chunk : infectedChunks) chunks.add(StringTag.valueOf(chunk));
        tag.put("InfectedChunks", chunks);
        return tag;
    }

    public boolean isGrowthPaused() { return growthPaused || redstoneStop; }

    public void setGrowthPaused(boolean paused) {
        if (growthPaused != paused) {
            growthPaused = paused;
            setDirty();
        }
    }

    /** Independent Queen redstone latch; manual operator pause is not overwritten by an unpowered port. */
    public void setRedstoneStop(boolean stopped) {
        if (redstoneStop != stopped) {
            redstoneStop = stopped;
            setDirty();
        }
    }

    public boolean isRedstoneStopped() { return redstoneStop; }

    public String getOwnerUuid() { return ownerUuid; }

    public void setOwnerUuid(String uuid) {
        String next = uuid == null ? "" : uuid;
        if (!ownerUuid.equals(next)) {
            ownerUuid = next;
            setDirty();
        }
    }

    public void recordChunk(ServerLevel level, BlockPos pos) {
        if (infectedChunks.size() >= HiveConfig.MAX_TRACKED_CHUNKS.get()) return;
        String key = level.dimension().location() + ":" + (pos.getX() >> 4) + "," + (pos.getZ() >> 4);
        if (infectedChunks.add(key)) setDirty();
    }

    public int getInfectedChunkCount() { return infectedChunks.size(); }

    public List<String> getInfectedChunks() {
        return new ArrayList<>(infectedChunks);
    }

    public boolean isProtected(ServerPlayer player) {
        return ownerUuid.isBlank() || ownerUuid.equals(player.getStringUUID());
    }

    public static boolean isProtected(Player player) {
        if (!(player instanceof ServerPlayer serverPlayer)) return true;
        return get(serverPlayer.serverLevel()).isProtected(serverPlayer);
    }

    public static boolean isHostilePlayer(net.minecraft.world.entity.LivingEntity entity) {
        if (!(entity instanceof ServerPlayer serverPlayer)) return false;
        HiveWorldState state = get(serverPlayer.serverLevel());
        return !state.ownerUuid.isBlank() && !state.isProtected(serverPlayer);
    }
}
