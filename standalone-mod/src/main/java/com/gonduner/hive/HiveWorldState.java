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
    private final Set<String> seededChunks = new TreeSet<>();
    private final Set<String> siegeSeededChunks = new TreeSet<>();
    private final Set<String> reclaimedColonySites = new TreeSet<>();
    private final Set<String> colonyOutposts = new TreeSet<>();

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
        readStringSet(tag, "InfectedChunks", state.infectedChunks);
        readStringSet(tag, "SeededChunks", state.seededChunks);
        readStringSet(tag, "SiegeSeededChunks", state.siegeSeededChunks);
        readStringSet(tag, "ReclaimedColonySites", state.reclaimedColonySites);
        readStringSet(tag, "ColonyOutposts", state.colonyOutposts);
        return state;
    }

    private static void readStringSet(CompoundTag tag, String key, Set<String> destination) {
        ListTag values = tag.getList(key, Tag.TAG_STRING);
        for (Tag entry : values) {
            if (entry instanceof StringTag stringTag) destination.add(stringTag.getAsString());
        }
    }

    @Override
    public CompoundTag save(CompoundTag tag, HolderLookup.Provider registries) {
        tag.putBoolean("GrowthPaused", growthPaused);
        tag.putBoolean("RedstoneStop", redstoneStop);
        tag.putString("OwnerUUID", ownerUuid);
        writeStringSet(tag, "InfectedChunks", infectedChunks);
        writeStringSet(tag, "SeededChunks", seededChunks);
        writeStringSet(tag, "SiegeSeededChunks", siegeSeededChunks);
        writeStringSet(tag, "ReclaimedColonySites", reclaimedColonySites);
        writeStringSet(tag, "ColonyOutposts", colonyOutposts);
        return tag;
    }

    private static void writeStringSet(CompoundTag tag, String key, Set<String> values) {
        ListTag list = new ListTag();
        for (String value : values) list.add(StringTag.valueOf(value));
        tag.put(key, list);
    }

    public boolean isGrowthPaused() { return growthPaused || redstoneStop; }
    public void setGrowthPaused(boolean paused) {
        if (growthPaused != paused) {
            growthPaused = paused;
            setDirty();
        }
    }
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

    private static String chunkKey(ServerLevel level, BlockPos pos) {
        return level.dimension().location() + ":" + (pos.getX() >> 4) + "," + (pos.getZ() >> 4);
    }

    public void recordChunk(ServerLevel level, BlockPos pos) {
        if (infectedChunks.size() >= HiveConfig.MAX_TRACKED_CHUNKS.get()) return;
        if (infectedChunks.add(chunkKey(level, pos))) setDirty();
    }

    public boolean isChunkSeeded(ServerLevel level, BlockPos pos) {
        return seededChunks.contains(chunkKey(level, pos));
    }

    public boolean canTrackMoreSeededChunks() {
        return seededChunks.size() < HiveConfig.MAX_SEEDED_CHUNKS.get();
    }

    public boolean markChunkSeeded(ServerLevel level, BlockPos pos) {
        if (!canTrackMoreSeededChunks()) return false;
        boolean added = seededChunks.add(chunkKey(level, pos));
        if (added) setDirty();
        return added;
    }

    public boolean isSiegeChunkSeeded(ServerLevel level, BlockPos pos) {
        return siegeSeededChunks.contains(chunkKey(level, pos));
    }

    public boolean canTrackMoreSiegeChunks() {
        return siegeSeededChunks.size() < HiveConfig.MAX_SEEDED_CHUNKS.get();
    }

    public boolean markSiegeChunkSeeded(ServerLevel level, BlockPos pos) {
        if (!canTrackMoreSiegeChunks()) return false;
        boolean added = siegeSeededChunks.add(chunkKey(level, pos));
        if (added) setDirty();
        return added;
    }

    public int getInfectedChunkCount() { return infectedChunks.size(); }
    public int getSeededChunkCount() { return seededChunks.size(); }
    public int getSiegeSeededChunkCount() { return siegeSeededChunks.size(); }
    public int getReclaimedColonySiteCount() { return reclaimedColonySites.size(); }
    public List<String> getInfectedChunks() { return new ArrayList<>(infectedChunks); }

    private static String colonySiteKey(ServerLevel level, BlockPos pos) {
        return level.dimension().location() + "|" + pos.getX() + "|" + pos.getY() + "|" + pos.getZ();
    }

    public void recordReclaimedColonySite(ServerLevel level, BlockPos pos) {
        if (reclaimedColonySites.size() >= 128) return;
        if (reclaimedColonySites.add(colonySiteKey(level, pos))) setDirty();
    }

    public List<BlockPos> getReclaimedColonySites(ServerLevel level) {
        List<BlockPos> positions = new ArrayList<>();
        String prefix = level.dimension().location() + "|";
        for (String key : reclaimedColonySites) {
            if (!key.startsWith(prefix)) continue;
            String[] parts = key.split("\\|", 4);
            if (parts.length != 4) continue;
            try {
                positions.add(new BlockPos(
                        Integer.parseInt(parts[1]),
                        Integer.parseInt(parts[2]),
                        Integer.parseInt(parts[3])));
            } catch (NumberFormatException ignored) {
                // Ignore invalid legacy/corrupt site entries.
            }
        }
        return positions;
    }

    private static String colonyOutpostKey(ServerLevel level, String mindUuid) {
        return level.dimension().location() + "|" + mindUuid;
    }

    public boolean hasColonyOutpost(ServerLevel level, String mindUuid) {
        return colonyOutposts.contains(colonyOutpostKey(level, mindUuid));
    }

    public void markColonyOutpost(ServerLevel level, String mindUuid) {
        if (colonyOutposts.add(colonyOutpostKey(level, mindUuid))) setDirty();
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
