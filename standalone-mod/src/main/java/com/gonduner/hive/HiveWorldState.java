package com.gonduner.hive;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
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
    private boolean seedingPaused;
    private boolean redstoneStop;
    private String ownerUuid = "";
    private final Set<String> infectedChunks = new TreeSet<>();
    private final Set<String> seededChunks = new TreeSet<>();
    private final Set<String> siegeSeededChunks = new TreeSet<>();
    private final Set<String> reclaimedColonySites = new TreeSet<>();
    private final Set<String> colonyOutposts = new TreeSet<>();
    private final Map<String, String> whitelist = new TreeMap<>();
    private final Map<String, ProtectionWard> protectionWards = new TreeMap<>();
    private final Set<String> protectedChunks = new TreeSet<>();
    private final Set<String> poweredControlPorts = new TreeSet<>();

    public record WhitelistEntry(String uuid, String name) {}
    public record ProtectionWard(String dimension, int x, int y, int z, String ownerUuid, String ownerName) {}

    public static HiveWorldState get(MinecraftServer server) {
        return server.overworld().getDataStorage().computeIfAbsent(FACTORY, DATA_NAME);
    }

    public static HiveWorldState get(ServerLevel level) {
        return get(level.getServer());
    }

    public static HiveWorldState load(CompoundTag tag, HolderLookup.Provider registries) {
        HiveWorldState state = new HiveWorldState();
        state.growthPaused = tag.getBoolean("GrowthPaused");
        state.seedingPaused = tag.getBoolean("SeedingPaused");
        state.redstoneStop = tag.getBoolean("RedstoneStop");
        state.ownerUuid = tag.getString("OwnerUUID");
        readStringSet(tag, "PoweredControlPorts", state.poweredControlPorts);
        readStringSet(tag, "InfectedChunks", state.infectedChunks);
        readStringSet(tag, "SeededChunks", state.seededChunks);
        readStringSet(tag, "SiegeSeededChunks", state.siegeSeededChunks);
        readStringSet(tag, "ReclaimedColonySites", state.reclaimedColonySites);
        readStringSet(tag, "ColonyOutposts", state.colonyOutposts);

        ListTag whitelistTags = tag.getList("Whitelist", Tag.TAG_COMPOUND);
        for (Tag entry : whitelistTags) {
            if (!(entry instanceof CompoundTag value)) continue;
            String uuid = value.getString("UUID");
            String name = value.getString("Name");
            if (!uuid.isBlank()) state.whitelist.put(uuid, name.isBlank() ? uuid : name);
        }

        ListTag wardTags = tag.getList("ProtectionWards", Tag.TAG_COMPOUND);
        for (Tag entry : wardTags) {
            if (!(entry instanceof CompoundTag value)) continue;
            String dimension = value.getString("Dimension");
            String owner = value.getString("OwnerUUID");
            if (dimension.isBlank() || owner.isBlank()) continue;
            ProtectionWard ward = new ProtectionWard(dimension, value.getInt("X"), value.getInt("Y"),
                    value.getInt("Z"), owner, value.getString("OwnerName"));
            state.protectionWards.put(wardKey(dimension, ward.x(), ward.y(), ward.z()), ward);
        }
        // Older builds serialised the legacy owner as an apparent whitelist entry.
        // Keep the dedicated OwnerUUID field authoritative, but remove that synthetic
        // entry so /hive owner clear remains effective after a restart.
        String legacyEntryName = state.whitelist.get(state.ownerUuid);
        if (!state.ownerUuid.isBlank() && "legacy owner".equals(legacyEntryName)) {
            state.whitelist.remove(state.ownerUuid);
        }
        state.rebuildProtectedChunks();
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
        tag.putBoolean("SeedingPaused", seedingPaused);
        tag.putBoolean("RedstoneStop", redstoneStop);
        tag.putString("OwnerUUID", ownerUuid);
        writeStringSet(tag, "PoweredControlPorts", poweredControlPorts);
        writeStringSet(tag, "InfectedChunks", infectedChunks);
        writeStringSet(tag, "SeededChunks", seededChunks);
        writeStringSet(tag, "SiegeSeededChunks", siegeSeededChunks);
        writeStringSet(tag, "ReclaimedColonySites", reclaimedColonySites);
        writeStringSet(tag, "ColonyOutposts", colonyOutposts);

        ListTag whitelistTags = new ListTag();
        for (Map.Entry<String, String> entry : whitelist.entrySet()) {
            CompoundTag value = new CompoundTag();
            value.putString("UUID", entry.getKey());
            value.putString("Name", entry.getValue());
            whitelistTags.add(value);
        }
        tag.put("Whitelist", whitelistTags);

        ListTag wardTags = new ListTag();
        for (ProtectionWard ward : protectionWards.values()) {
            CompoundTag value = new CompoundTag();
            value.putString("Dimension", ward.dimension());
            value.putInt("X", ward.x());
            value.putInt("Y", ward.y());
            value.putInt("Z", ward.z());
            value.putString("OwnerUUID", ward.ownerUuid());
            value.putString("OwnerName", ward.ownerName());
            wardTags.add(value);
        }
        tag.put("ProtectionWards", wardTags);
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

    public boolean isSeedingPaused() { return seedingPaused; }
    public void setSeedingPaused(boolean paused) {
        if (seedingPaused != paused) {
            seedingPaused = paused;
            setDirty();
        }
    }

    public void setControlPortPower(ServerLevel level, BlockPos pos, boolean powered) {
        String key = controlPortKey(level, pos);
        boolean changed = powered ? poweredControlPorts.add(key) : poweredControlPorts.remove(key);
        boolean shouldStop = !poweredControlPorts.isEmpty();
        if (redstoneStop != shouldStop) {
            redstoneStop = shouldStop;
            changed = true;
        }
        if (changed) setDirty();
    }

    public void removeControlPort(ServerLevel level, BlockPos pos) {
        String key = controlPortKey(level, pos);
        boolean changed = poweredControlPorts.remove(key);
        boolean shouldStop = !poweredControlPorts.isEmpty();
        if (redstoneStop != shouldStop) {
            redstoneStop = shouldStop;
            changed = true;
        }
        if (changed) setDirty();
    }

    private static String controlPortKey(ServerLevel level, BlockPos pos) {
        return level.dimension().location() + "|" + pos.getX() + "|" + pos.getY() + "|" + pos.getZ();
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

    public boolean addWhitelistedPlayer(String uuid, String name) {
        if (uuid == null || uuid.isBlank()) return false;
        String displayName = name == null || name.isBlank() ? uuid : name;
        String previous = whitelist.put(uuid, displayName);
        if (!displayName.equals(previous)) setDirty();
        return previous == null;
    }

    public boolean removeWhitelistedPlayer(String uuid) {
        if (uuid == null || uuid.isBlank()) return false;
        boolean removed = whitelist.remove(uuid) != null;
        if (ownerUuid.equals(uuid)) {
            ownerUuid = "";
            removed = true;
        }
        if (removed) setDirty();
        return removed;
    }

    public void clearWhitelist() {
        if (!whitelist.isEmpty() || !ownerUuid.isBlank()) {
            whitelist.clear();
            ownerUuid = "";
            setDirty();
        }
    }

    public boolean isWhitelisted(ServerPlayer player) {
        String uuid = player.getStringUUID();
        return ownerUuid.equals(uuid) || whitelist.containsKey(uuid);
    }

    public List<WhitelistEntry> getWhitelistEntries() {
        List<WhitelistEntry> entries = new ArrayList<>();
        for (Map.Entry<String, String> entry : whitelist.entrySet()) {
            entries.add(new WhitelistEntry(entry.getKey(), entry.getValue()));
        }
        if (!ownerUuid.isBlank() && !whitelist.containsKey(ownerUuid)) {
            entries.add(new WhitelistEntry(ownerUuid, "legacy owner"));
        }
        return entries;
    }

    private static String wardKey(String dimension, int x, int y, int z) {
        return dimension + "|" + x + "|" + y + "|" + z;
    }

    public boolean registerProtectionWard(ServerLevel level, BlockPos pos, ServerPlayer owner) {
        String dimension = level.dimension().location().toString();
        String key = wardKey(dimension, pos.getX(), pos.getY(), pos.getZ());
        if (protectionWards.containsKey(key)
                || protectionWards.size() >= HiveConfig.MAX_PROTECTION_WARDS.get()) return false;
        ProtectionWard ward = new ProtectionWard(dimension, pos.getX(), pos.getY(), pos.getZ(),
                owner.getStringUUID(), owner.getGameProfile().getName());
        protectionWards.put(key, ward);
        rebuildProtectedChunks();
        setDirty();
        return true;
    }

    public void removeProtectionWard(ServerLevel level, BlockPos pos) {
        String key = wardKey(level.dimension().location().toString(), pos.getX(), pos.getY(), pos.getZ());
        if (protectionWards.remove(key) != null) {
            rebuildProtectedChunks();
            setDirty();
        }
    }

    public ProtectionWard getProtectionWard(ServerLevel level, BlockPos pos) {
        return protectionWards.get(wardKey(level.dimension().location().toString(),
                pos.getX(), pos.getY(), pos.getZ()));
    }

    public List<ProtectionWard> getProtectionWards() {
        return new ArrayList<>(protectionWards.values());
    }

    public int getProtectionWardCount() { return protectionWards.size(); }

    private static String protectedChunkKey(String dimension, int chunkX, int chunkZ) {
        return dimension + "|" + chunkX + "|" + chunkZ;
    }

    /** Rebuilds the compact coverage index; overlapping wards remain protected if one is removed. */
    private void rebuildProtectedChunks() {
        protectedChunks.clear();
        for (ProtectionWard ward : protectionWards.values()) {
            int centreX = ward.x() >> 4;
            int centreZ = ward.z() >> 4;
            for (int dx = -1; dx <= 1; dx++) {
                for (int dz = -1; dz <= 1; dz++) {
                    protectedChunks.add(protectedChunkKey(ward.dimension(), centreX + dx, centreZ + dz));
                }
            }
        }
    }

    /** The ward protects the anchor's chunk and the eight chunks surrounding it. */
    public boolean isWardProtected(ServerLevel level, BlockPos pos) {
        String dimension = level.dimension().location().toString();
        return protectedChunks.contains(protectedChunkKey(dimension, pos.getX() >> 4, pos.getZ() >> 4));
    }

    public boolean isProtected(ServerPlayer player) {
        return isWhitelisted(player) || isWardProtected(player.serverLevel(), player.blockPosition());
    }

    public static boolean isProtected(Player player) {
        if (!(player instanceof ServerPlayer serverPlayer)) return true;
        return get(serverPlayer.serverLevel()).isProtected(serverPlayer);
    }

    /** Players are hostile by default; only the UUID whitelist and Nullfield areas are safe. */
    public static boolean isHostilePlayer(net.minecraft.world.entity.LivingEntity entity) {
        if (!(entity instanceof ServerPlayer serverPlayer)) return false;
        return !get(serverPlayer.serverLevel()).isProtected(serverPlayer);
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
                positions.add(new BlockPos(Integer.parseInt(parts[1]),
                        Integer.parseInt(parts[2]), Integer.parseInt(parts[3])));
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
}
