package com.gonduner.hive;

import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.util.RandomSource;
import net.minecraft.world.entity.Mob;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.level.levelgen.Heightmap;
import net.minecraft.world.phys.AABB;
import net.neoforged.neoforge.event.entity.living.LivingDeathEvent;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

/**
 * Gradual takeover of Proto Hivemind colonies.
 *
 * Only the five documented Proto dome materials are converted on the two wall
 * shells. Death sites additionally reclaim Brain Remnants and the two Spore
 * structure blocks that can lead back to a new colony. No chunks are force-loaded.
 */
public final class HiveColonySiege {
    private static final int MIND_DISCOVERY_RADIUS = 128;
    private static final int INNER_DOME_RADIUS = 16;
    private static final int OUTER_DOME_RADIUS = 32;
    private static final int OUTPOST_RADIUS_MIN = 34;
    private static final int OUTPOST_RADIUS_MAX = 40;

    private HiveColonySiege() {
    }

    public static void onServerTick(ServerTickEvent.Post event) {
        long tick = event.getServer().getTickCount();
        int interval = HiveConfig.COLONY_SIEGE_INTERVAL_TICKS.get();
        if (tick % interval != 0) return;

        for (ServerLevel level : event.getServer().getAllLevels()) {
            if (!HiveGrowth.isGrowthEnabled(level)) continue;

            Set<UUID> processedMinds = new HashSet<>();
            for (ServerPlayer player : level.players()) {
                AABB discoveryArea = new AABB(player.blockPosition()).inflate(MIND_DISCOVERY_RADIUS);
                for (Mob mind : level.getEntitiesOfClass(
                        Mob.class, discoveryArea, HiveGrowth::isSporeProtoHivemindType)) {
                    if (!mind.isAlive() || !processedMinds.add(mind.getUUID())) continue;

                    assimilateDomeShells(level, mind.blockPosition(), mind.getRandom());
                    suppressProtoResistance(level, mind);

                    if (tick % 600 == 0) {
                        establishOuterOutpost(level, mind);
                    }
                }
            }

            // Death sites are saved in world data, so cleanup resumes after restarts
            // and continues even after the Proto entity has disappeared.
            if (tick % 200 == 0) {
                for (BlockPos site : HiveWorldState.get(level).getReclaimedColonySites(level)) {
                    assimilateDomeShells(level, site, level.getRandom());
                    reclaimDeathCore(level, site);
                }
            }
        }
    }

    public static void onLivingDeath(LivingDeathEvent event) {
        var entity = event.getEntity();
        if (!HiveGrowth.isSporeProtoHivemindType(entity)
                && !HiveGrowth.isSporeHivetumorType(entity)) return;
        if (!(entity.level() instanceof ServerLevel level)) return;

        HiveWorldState.get(level).recordReclaimedColonySite(level, entity.blockPosition());
    }

    private static void assimilateDomeShells(ServerLevel level, BlockPos center, RandomSource random) {
        int maximumConversions = HiveConfig.COLONY_DOME_CONVERSIONS.get();
        int samples = HiveConfig.COLONY_DOME_SAMPLES.get();
        int converted = 0;
        int playerBuffer = HiveConfig.COLONY_REPLACEMENT_PLAYER_BUFFER.get();

        for (int attempt = 0; attempt < samples && converted < maximumConversions; attempt++) {
            BlockPos targetPos = sampleDomeShell(center, random);
            if (!level.hasChunkAt(targetPos)
                    || level.getBlockEntity(targetPos) != null
                    || !HiveGrowth.isClearOfPlayers(level, targetPos, playerBuffer)) continue;

            BlockState target = level.getBlockState(targetPos);
            if (!HiveGrowth.isSporeDomeBlock(target)) continue;

            if (level.setBlockAndUpdate(targetPos, HiveMod.HIVE_CARAPACE.get().defaultBlockState())) {
                HiveWorldState.get(level).recordChunk(level, targetPos);
                converted++;
            }
        }
    }

    private static BlockPos sampleDomeShell(BlockPos center, RandomSource random) {
        double vertical = random.nextDouble() * 2.0D - 1.0D;
        double angle = random.nextDouble() * (Math.PI * 2.0D);
        double horizontal = Math.sqrt(Math.max(0.0D, 1.0D - vertical * vertical));
        double radius = random.nextBoolean() ? INNER_DOME_RADIUS : OUTER_DOME_RADIUS;
        radius += random.nextDouble() * 1.2D - 0.6D;

        double dx = horizontal * Math.cos(angle) * radius;
        double dy = vertical * radius;
        double dz = horizontal * Math.sin(angle) * radius;
        return BlockPos.containing(
                center.getX() + 0.5D + dx,
                center.getY() + dy,
                center.getZ() + 0.5D + dz);
    }

    private static void suppressProtoResistance(ServerLevel level, Mob mind) {
        if (HiveWorldState.get(level).isWardProtected(level, mind.blockPosition())) return;
        AABB siegeArea = new AABB(mind.blockPosition()).inflate(64.0D);
        boolean hasSiegeBreaker = !level.getEntitiesOfClass(
                HiveSiegebreakerEntity.class, siegeArea, Mob::isAlive).isEmpty();
        if (hasSiegeBreaker) {
            // Spore grants the Proto Resistance while below half health only when it
            // does not have Weakness. This gives the assault unit a countermeasure.
            mind.addEffect(new net.minecraft.world.effect.MobEffectInstance(
                    net.minecraft.world.effect.MobEffects.WEAKNESS, 100, 0));
        }
    }

    private static void establishOuterOutpost(ServerLevel level, Mob mind) {
        HiveWorldState state = HiveWorldState.get(level);
        String mindId = mind.getStringUUID();
        if (state.hasColonyOutpost(level, mindId)) return;

        RandomSource random = mind.getRandom();
        for (int attempt = 0; attempt < 32; attempt++) {
            double angle = random.nextDouble() * (Math.PI * 2.0D);
            int radius = OUTPOST_RADIUS_MIN
                    + random.nextInt(OUTPOST_RADIUS_MAX - OUTPOST_RADIUS_MIN + 1);
            int x = (int) Math.floor(mind.getX() + Math.cos(angle) * radius);
            int z = (int) Math.floor(mind.getZ() + Math.sin(angle) * radius);
            BlockPos chunkProbe = new BlockPos(x, mind.blockPosition().getY(), z);
            if (!level.hasChunkAt(chunkProbe)) continue;

            int surfaceY = level.getHeight(Heightmap.Types.MOTION_BLOCKING_NO_LEAVES, x, z);
            if (surfaceY <= level.getMinBuildHeight()) continue;

            BlockPos groundPos = new BlockPos(x, surfaceY - 1, z);
            BlockPos airPos = groundPos.above();
            if (!level.hasChunkAt(groundPos) || !level.hasChunkAt(airPos)
                    || level.getBlockEntity(groundPos) != null
                    || level.getBlockEntity(airPos) != null
                    || !HiveGrowth.isClearOfPlayers(level, groundPos, HiveConfig.PLAYER_SAFE_RADIUS.get())
                    || !level.getBlockState(airPos).isAir()
                    || !level.getFluidState(airPos).isEmpty()) continue;

            BlockState ground = level.getBlockState(groundPos);
            if (!HiveGrowth.isNaturalSeedTarget(ground) && !HiveGrowth.isSporeDomeBlock(ground)) continue;

            if (level.setBlockAndUpdate(groundPos, HiveMod.HIVE_CORE.get().defaultBlockState())) {
                state.recordChunk(level, groundPos);
                state.markColonyOutpost(level, mindId);
                return;
            }
        }
    }

    private static void reclaimDeathCore(ServerLevel level, BlockPos center) {
        boolean hiveCoreFound = false;
        int playerBuffer = HiveConfig.COLONY_REPLACEMENT_PLAYER_BUFFER.get();

        // The Proto places Brain Remnants and biomass in this bounded death footprint.
        // Iterate it deterministically so the regrowth blocks cannot be missed by random sampling.
        for (int dx = -3; dx <= 3; dx++) {
            for (int dy = -2; dy <= 1; dy++) {
                for (int dz = -3; dz <= 3; dz++) {
                    BlockPos targetPos = center.offset(dx, dy, dz);
                    if (!level.hasChunkAt(targetPos) || level.getBlockEntity(targetPos) != null
                            || !HiveGrowth.isClearOfPlayers(level, targetPos, playerBuffer)) continue;

                    BlockState target = level.getBlockState(targetPos);
                    if (!HiveGrowth.isSporeReclamationTarget(target)) {
                        if (target.is(HiveMod.HIVE_CORE.get())) hiveCoreFound = true;
                        continue;
                    }

                    BlockState replacement;
                    if (HiveGrowth.isSporeBrainRemnants(target)
                            && !hiveCoreFound
                            && HiveGrowth.isClearOfPlayers(level, targetPos, HiveConfig.PLAYER_SAFE_RADIUS.get())) {
                        replacement = HiveMod.HIVE_CORE.get().defaultBlockState();
                        hiveCoreFound = true;
                    } else if (HiveGrowth.isSporeDomeBlock(target)
                            || HiveGrowth.isSporeBrainRemnants(target)) {
                        replacement = HiveMod.HIVE_CARAPACE.get().defaultBlockState();
                    } else {
                        replacement = HiveMod.HIVE_BLIGHT.get().defaultBlockState();
                    }

                    if (level.setBlockAndUpdate(targetPos, replacement)) {
                        HiveWorldState.get(level).recordChunk(level, targetPos);
                    }
                }
            }
        }
    }
}
