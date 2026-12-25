package com.gonduner.hive;

import java.util.List;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.levelgen.Heightmap;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.state.BlockState;
import net.neoforged.neoforge.event.tick.ServerTickEvent;

/**
 * Autonomous world infection director.
 * Searches only already-loaded surface chunks around active players.
 */
public final class HiveWorldInfection {
    private HiveWorldInfection() {
    }

    public static void onServerTick(ServerTickEvent.Post event) {
        if (!HiveConfig.NATURAL_SEEDING_ENABLED.get()) return;
        int interval = HiveConfig.WORLD_SEED_INTERVAL_TICKS.get();
        if (event.getServer().getTickCount() % interval != 0) return;

        for (ServerLevel level : event.getServer().getAllLevels()) {
            seedAroundPlayers(level);
        }
    }

    private static void seedAroundPlayers(ServerLevel level) {
        if (!HiveGrowth.isGrowthEnabled(level)) return;
        List<ServerPlayer> players = level.players();
        if (players.isEmpty()) return;

        HiveWorldState worldState = HiveWorldState.get(level);
        if (worldState.isSeedingPaused()) return;
        if (!worldState.canTrackMoreSeededChunks() && !worldState.canTrackMoreSiegeChunks()) return;

        int maximumSeeds = HiveConfig.WORLD_SEEDS_PER_CYCLE.get();
        int placed = 0;
        int configuredMin = HiveConfig.WORLD_SEED_MIN_RADIUS.get();
        int configuredMax = Math.max(configuredMin, HiveConfig.WORLD_SEED_MAX_RADIUS.get());
        int radiusRange = configuredMax - configuredMin + 1;

        for (ServerPlayer player : players) {
            if (placed >= maximumSeeds) break;

            for (int attempt = 0; attempt < 16 && placed < maximumSeeds; attempt++) {
                RandomSource random = player.getRandom();
                double angle = random.nextDouble() * (Math.PI * 2.0D);
                int distance = configuredMin + random.nextInt(radiusRange);
                int x = (int) Math.floor(player.getX() + Math.cos(angle) * distance);
                int z = (int) Math.floor(player.getZ() + Math.sin(angle) * distance);

                // hasChunkAt is checked before getHeight so this seeder never requests a new chunk.
                BlockPos chunkProbe = new BlockPos(x, player.blockPosition().getY(), z);
                if (!level.hasChunkAt(chunkProbe)) continue;

                int surfaceY = level.getHeight(Heightmap.Types.MOTION_BLOCKING_NO_LEAVES, x, z);
                if (surfaceY <= level.getMinBuildHeight()) continue;

                BlockPos groundPos = new BlockPos(x, surfaceY - 1, z);
                if (!level.hasChunkAt(groundPos)) continue;
                if (!HiveGrowth.isClearOfPlayers(level, groundPos, HiveConfig.PLAYER_SAFE_RADIUS.get())) continue;

                BlockState ground = level.getBlockState(groundPos);
                if (level.getBlockEntity(groundPos) != null) continue;
                boolean naturalGround = HiveGrowth.isNaturalSeedTarget(ground);
                boolean sporeBlock = HiveGrowth.isSporeTarget(ground);
                boolean sporeFront = sporeBlock || HiveGrowth.hasSporeBlockNear(level, groundPos,
                        HiveConfig.SIEGE_SEED_RADIUS.get(), random);

                if (sporeFront) {
                    if ((!naturalGround && !sporeBlock)
                            || worldState.isSiegeChunkSeeded(level, groundPos)
                            || !worldState.canTrackMoreSiegeChunks()) continue;
                } else {
                    if (worldState.isChunkSeeded(level, groundPos) || !naturalGround
                            || !worldState.canTrackMoreSeededChunks()) continue;
                }

                Block seedBlock = sporeFront ? HiveMod.HIVE_CORE.get()
                        : (random.nextInt(HiveConfig.WORLD_CORE_SEED_CHANCE.get()) == 0
                                ? HiveMod.HIVE_CORE.get() : HiveMod.HIVE_BIOMASS.get());

                if (!level.setBlockAndUpdate(groundPos, seedBlock.defaultBlockState())) continue;
                worldState.markChunkSeeded(level, groundPos);
                if (sporeFront) worldState.markSiegeChunkSeeded(level, groundPos);
                worldState.recordChunk(level, groundPos);
                placed++;
            }
        }
    }
}
