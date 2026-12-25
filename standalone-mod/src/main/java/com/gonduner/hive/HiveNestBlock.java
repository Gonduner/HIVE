package com.gonduner.hive;

import net.minecraft.core.BlockPos;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.util.RandomSource;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.entity.Mob;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.phys.AABB;

public final class HiveNestBlock extends Block {
    public HiveNestBlock(Properties properties) { super(properties); }

    @Override
    public void randomTick(BlockState state, ServerLevel level, BlockPos pos, RandomSource random) {
        if (!HiveGrowth.isGrowthEnabled(level)) return;

        HiveGrowth.growNestStructure(level, pos, random);
        HiveGrowth.trySeedBastion(level, pos, random);
        if (random.nextInt(5) == 0) HiveGrowth.growCable(level, pos, random);

        AABB siegeArea = new AABB(pos).inflate(48.0D);
        var sporeThreats = level.getEntitiesOfClass(Mob.class, siegeArea, HiveGrowth::isSporeMob);
        boolean commandThreat = sporeThreats.stream().anyMatch(HiveGrowth::isSporeCommandNode);
        boolean sporeContact = !sporeThreats.isEmpty();

        int spawnDenominator = HiveConfig.NEST_SPAWN_CHANCE.get();
        if (sporeContact) spawnDenominator = Math.max(2, spawnDenominator / 2);
        if (random.nextInt(spawnDenominator) != 0) return;
        if (!HiveGrowth.isClearOfPlayers(level, pos, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;

        // Count deployed siege organisms across a wider home territory so they can
        // leave the Nest to engage without immediately triggering unlimited brood production.
        AABB territory = new AABB(pos).inflate(72.0D);
        if (level.getEntitiesOfClass(HiveCrawlerEntity.class, territory).size()
                >= HiveConfig.MAX_ORGANISMS_PER_NEST.get()) return;

        // A second, wider cap prevents many nearby Nests from multiplying their
        // individual quotas into an uncontrolled mob spike on a busy server.
        AABB colonyArea = new AABB(pos).inflate(128.0D);
        if (level.getEntitiesOfClass(HiveCrawlerEntity.class, colonyArea).size()
                >= HiveConfig.MAX_ORGANISMS_PER_COLONY.get()) return;

        BlockPos spawnPos = pos.above();
        if (!level.hasChunkAt(spawnPos) || !level.getBlockState(spawnPos).isAir()
                || !level.getFluidState(spawnPos).isEmpty()) return;

        HiveCrawlerEntity organism;
        int siegeBreakerChance = commandThreat
                ? Math.max(2, HiveConfig.SIEGEBREAKER_CHANCE.get() / 3)
                : HiveConfig.SIEGEBREAKER_CHANCE.get();
        int reaperChance = sporeContact
                ? Math.max(2, HiveConfig.REAPER_CHANCE.get() / 2)
                : HiveConfig.REAPER_CHANCE.get();

        if (random.nextInt(siegeBreakerChance) == 0) {
            organism = HiveEntities.HIVE_SIEGEBREAKER.get().create(level);
        } else if (random.nextInt(reaperChance) == 0) {
            organism = HiveEntities.HIVE_REAPER.get().create(level);
        } else if (random.nextInt(HiveConfig.BRUTE_CHANCE.get()) == 0) {
            organism = HiveEntities.HIVE_BRUTE.get().create(level);
        } else {
            organism = HiveEntities.HIVE_CRAWLER.get().create(level);
        }
        if (organism == null) return;
        organism.moveTo(spawnPos.getX() + 0.5D, spawnPos.getY(), spawnPos.getZ() + 0.5D,
                random.nextFloat() * 360.0F, 0.0F);
        int deploymentRadius = organism instanceof HiveSiegebreakerEntity ? 72
                : organism instanceof HiveReaperEntity ? 56 : 24;
        organism.restrictTo(pos, deploymentRadius);
        level.addFreshEntity(organism);
    }
}
