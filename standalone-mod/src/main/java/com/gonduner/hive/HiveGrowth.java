package com.gonduner.hive;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;

import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.server.level.ServerPlayer;
import net.minecraft.util.RandomSource;
import net.minecraft.world.effect.MobEffectInstance;
import net.minecraft.world.effect.MobEffects;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.entity.Mob;
import net.minecraft.world.entity.MobCategory;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.Blocks;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.phys.AABB;

final class HiveGrowth {
    private static final Set<Block> NATURAL_TARGETS = Set.of(
            Blocks.DIRT, Blocks.GRASS_BLOCK, Blocks.COARSE_DIRT, Blocks.ROOTED_DIRT,
            Blocks.PODZOL, Blocks.MYCELIUM, Blocks.SAND, Blocks.RED_SAND,
            Blocks.GRAVEL, Blocks.CLAY, Blocks.MOSS_BLOCK, Blocks.SCULK,
            Blocks.SCULK_VEIN, Blocks.SOUL_SAND, Blocks.SOUL_SOIL
    );

    private static final Set<Block> VEIN_TARGETS = Set.of(
            Blocks.STONE, Blocks.DEEPSLATE, Blocks.TUFF, Blocks.ANDESITE,
            Blocks.DIORITE, Blocks.GRANITE, Blocks.COBBLESTONE,
            Blocks.COBBLED_DEEPSLATE, Blocks.NETHERRACK, Blocks.END_STONE,
            Blocks.BLACKSTONE, Blocks.BASALT
    );

    private static final Set<String> SPORE_TARGETS = Set.of(
            "spore:biomass_block", "spore:calcified_biomass_block",
            "spore:biomass_lump", "spore:hive_spawn",
            "spore:gastric_biomass_block", "spore:sicken_biomass_block",
            "spore:membrane_block", "spore:rooted_biomass", "spore:rooted_mycelium",
            "spore:freeze_burned_biomass", "spore:rotten_log", "spore:rotten_planks",
            "spore:rotten_scraps", "spore:rotten_slab", "spore:rotten_stair",
            "spore:infested_bricks", "spore:infested_clay",
            "spore:infested_cobbled_deepslate", "spore:infested_cobblestone",
            "spore:infested_deepslate", "spore:infested_dirt", "spore:infested_end_stone",
            "spore:infested_gravel", "spore:infested_netherrack",
            "spore:infested_red_sand", "spore:infested_sand",
            "spore:infested_soul_sand", "spore:infested_stone",
            "spore:infested_stone_bricks", "spore:organite", "spore:growths_big",
            "spore:growths_small", "spore:growth_mycelium", "spore:mycelium_veins",
            "spore:fungal_roots", "spore:glowshroom", "spore:fungal_stem_sapling",
            "spore:fungal_stem", "spore:fungal_stem_top", "spore:hanging_fungal_stem",
            "spore:underwater_fungal_stem", "spore:underwater_fungal_stem_top",
            "spore:bloomfung", "spore:bloomfung2", "spore:rotten_branch",
            "spore:rotten_bush", "spore:rotten_fern", "spore:rotten_grass",
            "spore:rotten_crops", "spore:wall_growths_fleshy", "spore:wall_growths_big",
            "spore:wall_growths", "spore:fungal_clamp", "spore:overgrown_spawner",
            "spore:infested_laboratory_block", "spore:infested_laboratory_block1",
            "spore:infested_laboratory_block2", "spore:infested_laboratory_block3"
    );

    private static final Set<String> SPORE_DOME_BLOCKS = Set.of(
            "spore:biomass_block",
            "spore:calcified_biomass_block",
            "spore:gastric_biomass_block",
            "spore:sicken_biomass_block",
            "spore:rooted_biomass"
    );

    private static final String SPORE_BRAIN_REMNANTS = "spore:brain_remnants";

    private static final List<String> SPORE_BIOMASS_PATH_HINTS = List.of(
            "biomass", "infested", "fung", "mycel", "growth", "membrane",
            "rotten", "root", "bloomfung", "organite", "scrap", "flesh",
            "sicken", "calcified", "gastric", "clamp", "stem", "spore"
    );

    private HiveGrowth() {
    }

    static boolean isSporeMob(LivingEntity entity) {
        ResourceLocation id = BuiltInRegistries.ENTITY_TYPE.getKey(entity.getType());
        return id != null && id.getNamespace().equals("spore") && entity.isAlive();
    }

    static boolean isSporeProtoHivemindType(LivingEntity entity) {
        ResourceLocation id = BuiltInRegistries.ENTITY_TYPE.getKey(entity.getType());
        if (id == null || !id.getNamespace().equals("spore")) return false;
        String path = id.getPath().toLowerCase(java.util.Locale.ROOT);
        return path.contains("proto") && path.contains("mind")
                || path.equals("hivemind") || path.equals("hive_mind");
    }

    static boolean isSporeHivetumorType(LivingEntity entity) {
        ResourceLocation id = BuiltInRegistries.ENTITY_TYPE.getKey(entity.getType());
        if (id == null || !id.getNamespace().equals("spore")) return false;
        String path = id.getPath().toLowerCase(java.util.Locale.ROOT);
        return path.contains("hivetumor") || path.contains("hive_tumor");
    }

    static boolean isSporeCommandNode(LivingEntity entity) {
        if (!isSporeMob(entity)) return false;
        ResourceLocation id = BuiltInRegistries.ENTITY_TYPE.getKey(entity.getType());
        String path = id.getPath().toLowerCase(java.util.Locale.ROOT);
        return isSporeProtoHivemindType(entity)
                || path.contains("phroto")
                || path.contains("reconstructed") && path.contains("mind")
                || isSporeHivetumorType(entity);
    }

    static boolean isSporeDomeBlock(BlockState state) {
        ResourceLocation id = BuiltInRegistries.BLOCK.getKey(state.getBlock());
        return id != null && SPORE_DOME_BLOCKS.contains(id.toString());
    }

    static boolean isSporeBrainRemnants(BlockState state) {
        ResourceLocation id = BuiltInRegistries.BLOCK.getKey(state.getBlock());
        return id != null && id.toString().equals(SPORE_BRAIN_REMNANTS);
    }

    static boolean isSporeReclamationTarget(BlockState state) {
        if (isSporeDomeBlock(state) || isSporeBrainRemnants(state)) return true;
        ResourceLocation id = BuiltInRegistries.BLOCK.getKey(state.getBlock());
        return id != null && (id.toString().equals("spore:hive_spawn")
                || id.toString().equals("spore:biomass_lump"));
    }

    static List<String> sporeThreatReport(ServerLevel level, BlockPos center, int radius) {
        AABB searchArea = new AABB(center).inflate(radius);
        Map<String, Integer> counts = new TreeMap<>();
        int commandNodes = 0;

        for (Mob mob : level.getEntitiesOfClass(Mob.class, searchArea, HiveGrowth::isSporeMob)) {
            ResourceLocation id = BuiltInRegistries.ENTITY_TYPE.getKey(mob.getType());
            if (id == null) continue;
            counts.merge(id.toString(), 1, Integer::sum);
            if (isSporeCommandNode(mob)) commandNodes++;
        }

        List<String> report = new ArrayList<>();
        int total = counts.values().stream().mapToInt(Integer::intValue).sum();
        report.add("Loaded Spore mobs within " + radius + " blocks: " + total
                + "; recognised Proto/Reconstructed Mind command nodes: " + commandNodes + ".");
        if (counts.isEmpty()) {
            report.add("No loaded Spore Mob entities were found in this area.");
        } else {
            counts.entrySet().stream()
                    .sorted((left, right) -> Integer.compare(right.getValue(), left.getValue()))
                    .limit(10)
                    .forEach(entry -> report.add(entry.getKey() + " x" + entry.getValue()));
        }
        report.add("This scan checks loaded living Mob entities only; it does not inspect dormant blocks or unloaded chunks.");
        return report;
    }

    static boolean hasSporeBlockNear(ServerLevel level, BlockPos origin, int radius, RandomSource random) {
        if (isSporeTarget(level.getBlockState(origin)) && level.getBlockEntity(origin) == null) return true;
        int radiusSquared = radius * radius;
        int sampleCount = Math.max(24, radius * 6);
        for (int i = 0; i < sampleCount; i++) {
            int dx = random.nextInt(radius * 2 + 1) - radius;
            int dy = random.nextInt(radius * 2 + 1) - radius;
            int dz = random.nextInt(radius * 2 + 1) - radius;
            if (dx * dx + dy * dy + dz * dz > radiusSquared) continue;
            BlockPos targetPos = origin.offset(dx, dy, dz);
            if (!level.hasChunkAt(targetPos) || level.getBlockEntity(targetPos) != null) continue;
            if (isSporeTarget(level.getBlockState(targetPos))) return true;
        }
        return false;
    }

    static void pressureSporeFront(ServerLevel level, BlockPos source, RandomSource random,
                                   int radius, int samples, int maxConversions, int chanceDenominator) {
        if (!isGrowthEnabled(level) || radius < 1 || samples < 1 || maxConversions < 1
                || chanceDenominator < 1 || random.nextInt(chanceDenominator) != 0
                || !isClearOfPlayers(level, source, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;

        int radiusSquared = radius * radius;
        int converted = 0;
        for (int i = 0; i < samples && converted < maxConversions; i++) {
            int dx = random.nextInt(radius * 2 + 1) - radius;
            int dy = random.nextInt(radius * 2 + 1) - radius;
            int dz = random.nextInt(radius * 2 + 1) - radius;
            int distanceSquared = dx * dx + dy * dy + dz * dz;
            if (distanceSquared == 0 || distanceSquared > radiusSquared) continue;

            BlockPos targetPos = source.offset(dx, dy, dz);
            if (!level.hasChunkAt(targetPos)
                    || !isClearOfPlayers(level, targetPos, HiveConfig.PLAYER_SAFE_RADIUS.get())
                    || level.getBlockEntity(targetPos) != null) continue;
            if (!isSporeTarget(level.getBlockState(targetPos))) continue;

            if (level.setBlockAndUpdate(targetPos, HiveMod.HIVE_BLIGHT.get().defaultBlockState())) {
                HiveWorldState.get(level).recordChunk(level, targetPos);
                converted++;
            }
        }
    }

    static boolean isNaturalSeedTarget(BlockState state) {
        return !state.isAir() && state.getFluidState().isEmpty()
                && NATURAL_TARGETS.contains(state.getBlock());
    }

    static boolean isGrowthEnabled(ServerLevel level) {
        return !HiveWorldState.get(level).isGrowthPaused();
    }

    static void setGrowthEnabled(ServerLevel level, boolean enabled) {
        HiveWorldState.get(level).setGrowthPaused(!enabled);
    }

    static boolean isClearOfPlayers(ServerLevel level, BlockPos pos, int radius) {
        if (HiveWorldState.get(level).isWardProtected(level, pos)) return false;
        AABB safetyBox = new AABB(pos).inflate(radius);
        return level.getEntitiesOfClass(ServerPlayer.class, safetyBox).isEmpty();
    }

    static void spread(ServerLevel level, BlockPos source, RandomSource random,
                       int chanceDenominator, int maxTargets, Block resultBlock, boolean sporeOnly) {
        spread(level, source, random, chanceDenominator, maxTargets, resultBlock, sporeOnly, false);
    }

    static void spreadCore(ServerLevel level, BlockPos source, RandomSource random,
                           int chanceDenominator, int maxTargets) {
        if (!isGrowthEnabled(level) || chanceDenominator < 1 || maxTargets < 1
                || random.nextInt(chanceDenominator) != 0
                || !isClearOfPlayers(level, source, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;
        List<Direction> directions = new ArrayList<>(List.of(Direction.values()));
        int converted = 0;
        for (int i = 0; i < Math.min(maxTargets, directions.size()) && converted < maxTargets; i++) {
            Direction direction = directions.remove(random.nextInt(directions.size()));
            BlockPos targetPos = source.relative(direction);
            if (!level.hasChunkAt(targetPos)
                    || !isClearOfPlayers(level, targetPos, HiveConfig.PLAYER_SAFE_RADIUS.get())) continue;
            BlockState target = level.getBlockState(targetPos);
            if (level.getBlockEntity(targetPos) != null || target.isAir()
                    || !target.getFluidState().isEmpty()) continue;
            Block output;
            if (isSporeTarget(target)) output = HiveMod.HIVE_BLIGHT.get();
            else if (VEIN_TARGETS.contains(target.getBlock())) output = HiveMod.HIVE_VEIN.get();
            else if (NATURAL_TARGETS.contains(target.getBlock())) output = HiveMod.HIVE_BIOMASS.get();
            else continue;
            if (level.setBlockAndUpdate(targetPos, output.defaultBlockState())) {
                HiveWorldState.get(level).recordChunk(level, targetPos);
                converted++;
            }
        }
    }

    private static void spread(ServerLevel level, BlockPos source, RandomSource random,
                               int chanceDenominator, int maxTargets, Block resultBlock,
                               boolean sporeOnly, boolean adaptAgainstSpore) {
        if (!isGrowthEnabled(level) || chanceDenominator < 1 || maxTargets < 1) return;
        if (random.nextInt(chanceDenominator) != 0) return;
        if (!isClearOfPlayers(level, source, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;

        List<Direction> directions = new ArrayList<>(List.of(Direction.values()));
        int attempts = Math.min(maxTargets, directions.size());
        int converted = 0;

        for (int i = 0; i < attempts && converted < maxTargets; i++) {
            Direction direction = directions.remove(random.nextInt(directions.size()));
            BlockPos targetPos = source.relative(direction);
            if (!level.hasChunkAt(targetPos)) continue;
            if (!isClearOfPlayers(level, targetPos, HiveConfig.PLAYER_SAFE_RADIUS.get())) continue;

            BlockState target = level.getBlockState(targetPos);
            if (level.getBlockEntity(targetPos) != null || !isInfectionTarget(target, sporeOnly)) continue;

            Block output = adaptAgainstSpore && isSporeTarget(target)
                    ? HiveMod.HIVE_BLIGHT.get() : resultBlock;
            if (level.setBlockAndUpdate(targetPos, output.defaultBlockState())) {
                HiveWorldState.get(level).recordChunk(level, targetPos);
                converted++;
            }
        }
    }

    static void spreadVein(ServerLevel level, BlockPos source, RandomSource random) {
        if (!isGrowthEnabled(level) || random.nextInt(HiveConfig.VEIN_SPREAD_CHANCE.get()) != 0
                || !isClearOfPlayers(level, source, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;
        List<Direction> directions = new ArrayList<>(List.of(Direction.values()));
        for (int i = 0; i < 2 && !directions.isEmpty(); i++) {
            Direction direction = directions.remove(random.nextInt(directions.size()));
            BlockPos targetPos = source.relative(direction);
            if (!level.hasChunkAt(targetPos)
                    || !isClearOfPlayers(level, targetPos, HiveConfig.PLAYER_SAFE_RADIUS.get())) continue;
            BlockState target = level.getBlockState(targetPos);
            if (level.getBlockEntity(targetPos) != null || !VEIN_TARGETS.contains(target.getBlock())) continue;
            if (level.setBlockAndUpdate(targetPos, HiveMod.HIVE_VEIN.get().defaultBlockState())) {
                HiveWorldState.get(level).recordChunk(level, targetPos);
                return;
            }
        }
    }

    private static boolean isInfectionTarget(BlockState state, boolean sporeOnly) {
        if (state.isAir() || !state.getFluidState().isEmpty()) return false;
        if (!sporeOnly && NATURAL_TARGETS.contains(state.getBlock())) return true;
        return isSporeTarget(state);
    }

    static boolean isSporeTarget(BlockState state) {
        ResourceLocation id = BuiltInRegistries.BLOCK.getKey(state.getBlock());
        if (id == null || !id.getNamespace().equals("spore")) return false;
        if (SPORE_TARGETS.contains(id.toString())) return true;

        String path = id.getPath().toLowerCase(java.util.Locale.ROOT);
        if (path.contains("hivemind") || path.contains("hive_mind")
                || path.contains("phroto") || (path.contains("proto") && path.contains("mind"))
                || path.contains("calamity")) return false;
        return SPORE_BIOMASS_PATH_HINTS.stream().anyMatch(path::contains);
    }

    static int sporeTargetCount() {
        return SPORE_TARGETS.size();
    }

    static List<String> missingSporeTargets() {
        List<String> missing = new ArrayList<>();
        for (String id : SPORE_TARGETS) {
            if (BuiltInRegistries.BLOCK.get(ResourceLocation.parse(id)) == Blocks.AIR) missing.add(id);
        }
        missing.sort(String::compareTo);
        return missing;
    }

    static void growCable(ServerLevel level, BlockPos source, RandomSource random) {
        if (!isGrowthEnabled(level) || random.nextInt(HiveConfig.CABLE_SPREAD_CHANCE.get()) != 0) return;
        if (!isClearOfPlayers(level, source, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;

        List<Direction> directions = new ArrayList<>(List.of(Direction.values()));
        Direction direction = directions.get(random.nextInt(directions.size()));
        BlockPos targetPos = source.relative(direction);
        if (!level.hasChunkAt(targetPos) || !isClearOfPlayers(level, targetPos, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;
        if (!level.getBlockState(targetPos).isAir() || !level.getFluidState(targetPos).isEmpty()) return;
        if (level.getBlockEntity(targetPos) != null) return;

        boolean attachedToSurface = false;
        for (Direction side : Direction.values()) {
            BlockPos neighbourPos = targetPos.relative(side);
            if (neighbourPos.equals(source) || !level.hasChunkAt(neighbourPos)) continue;
            if (level.getBlockState(neighbourPos).blocksMotion()) {
                attachedToSurface = true;
                break;
            }
        }
        if (attachedToSurface && level.setBlockAndUpdate(targetPos, HiveMod.HIVE_CABLE.get().defaultBlockState())) {
            HiveWorldState.get(level).recordChunk(level, targetPos);
        }
    }

    static void growNestStructure(ServerLevel level, BlockPos source, RandomSource random) {
        if (!isGrowthEnabled(level) || random.nextInt(HiveConfig.NEST_STRUCTURE_CHANCE.get()) != 0) return;
        if (!isClearOfPlayers(level, source, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;

        // Grow a broader eight-sided carapace perimeter around the brood chamber.
        int[][] perimeter = {
                {0, -1}, {0, 1}, {-1, 0}, {1, 0},
                {-1, -1}, {-1, 1}, {1, -1}, {1, 1}
        };
        int[] offset = perimeter[random.nextInt(perimeter.length)];
        BlockPos targetPos = source.offset(offset[0], 0, offset[1]);
        BlockPos supportPos = targetPos.below();

        if (!level.hasChunkAt(targetPos) || !level.hasChunkAt(supportPos)) return;
        if (!isClearOfPlayers(level, targetPos, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;
        if (!level.getBlockState(targetPos).isAir() || !level.getFluidState(targetPos).isEmpty()) return;
        if (!level.getBlockState(supportPos).blocksMotion() || level.getBlockEntity(targetPos) != null) return;

        if (level.setBlockAndUpdate(targetPos, HiveMod.HIVE_CARAPACE.get().defaultBlockState())) {
            HiveWorldState.get(level).recordChunk(level, targetPos);
        }
    }

    static void trySeedNest(ServerLevel level, BlockPos source, RandomSource random) {
        if (!isGrowthEnabled(level) || random.nextInt(HiveConfig.NEST_BUD_CHANCE.get()) != 0) return;
        BlockPos nestPos = source.above();
        if (!level.hasChunkAt(nestPos) || !isClearOfPlayers(level, source, HiveConfig.PLAYER_SAFE_RADIUS.get())
                || !isClearOfPlayers(level, nestPos, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;
        if (!level.getBlockState(nestPos).isAir() || !level.getFluidState(nestPos).isEmpty()
                || level.getBlockEntity(nestPos) != null) return;

        if (level.setBlockAndUpdate(nestPos, HiveMod.HIVE_NEST.get().defaultBlockState())) {
            HiveWorldState.get(level).recordChunk(level, nestPos);
        }
    }

    static void pulseSporeHostiles(ServerLevel level, BlockPos source, float damage,
                                   int radius, int witherTicks) {
        if (!isGrowthEnabled(level) || damage <= 0.0F || radius < 1
                || HiveWorldState.get(level).isWardProtected(level, source)) return;
        AABB area = new AABB(source).inflate(radius);
        for (Mob mob : level.getEntitiesOfClass(Mob.class, area)) {
            if (!isSporeMob(mob)
                    || HiveWorldState.get(level).isWardProtected(level, mob.blockPosition())) continue;
            double dx = mob.getX() - (source.getX() + 0.5D);
            double dy = mob.getY() - (source.getY() + 0.5D);
            double dz = mob.getZ() - (source.getZ() + 0.5D);
            if (dx * dx + dy * dy + dz * dz > radius * radius) continue;
            mob.hurt(level.damageSources().magic(), damage);
            if (mob.isAlive()) mob.addEffect(new MobEffectInstance(MobEffects.WITHER, witherTicks, 0));
        }
    }

    static void pulseHostiles(ServerLevel level, BlockPos source, float damage,
                              int radius, int witherTicks) {
        if (!isGrowthEnabled(level) || damage <= 0.0F || radius < 1
                || HiveWorldState.get(level).isWardProtected(level, source)) return;
        AABB area = new AABB(source).inflate(radius);
        for (Mob mob : level.getEntitiesOfClass(Mob.class, area)) {
            if (!mob.isAlive() || mob instanceof HiveCrawlerEntity
                    || HiveWorldState.get(level).isWardProtected(level, mob.blockPosition())) continue;
            if (mob.getType().getCategory() != MobCategory.MONSTER) continue;

            double dx = mob.getX() - (source.getX() + 0.5D);
            double dy = mob.getY() - (source.getY() + 0.5D);
            double dz = mob.getZ() - (source.getZ() + 0.5D);
            if (dx * dx + dy * dy + dz * dz > radius * radius) continue;
            mob.hurt(level.damageSources().magic(), damage);
            if (mob.isAlive()) mob.addEffect(new MobEffectInstance(MobEffects.WITHER, witherTicks, 0));
        }
    }

    static void trySeedSpire(ServerLevel level, BlockPos source, RandomSource random) {
        if (!isGrowthEnabled(level) || random.nextInt(160) != 0
                || !isClearOfPlayers(level, source, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;
        BlockPos targetPos = source.above();
        if (!level.hasChunkAt(targetPos) || !isClearOfPlayers(level, targetPos, HiveConfig.PLAYER_SAFE_RADIUS.get())
                || !level.getBlockState(targetPos).isAir() || !level.getFluidState(targetPos).isEmpty()
                || level.getBlockEntity(targetPos) != null) return;
        if (level.setBlockAndUpdate(targetPos, HiveMod.HIVE_SPIRE.get().defaultBlockState())) {
            HiveWorldState.get(level).recordChunk(level, targetPos);
        }
    }

    static void trySeedBastion(ServerLevel level, BlockPos source, RandomSource random) {
        if (!isGrowthEnabled(level) || random.nextInt(240) != 0
                || !isClearOfPlayers(level, source, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;
        Direction[] directions = {Direction.NORTH, Direction.EAST, Direction.SOUTH, Direction.WEST};
        Direction direction = directions[random.nextInt(directions.length)];
        BlockPos targetPos = source.relative(direction);
        BlockPos supportPos = targetPos.below();
        if (!level.hasChunkAt(targetPos) || !level.hasChunkAt(supportPos)
                || !isClearOfPlayers(level, targetPos, HiveConfig.PLAYER_SAFE_RADIUS.get())
                || !level.getBlockState(targetPos).isAir() || !level.getFluidState(targetPos).isEmpty()
                || !level.getBlockState(supportPos).blocksMotion()
                || level.getBlockEntity(targetPos) != null) return;
        if (level.setBlockAndUpdate(targetPos, HiveMod.HIVE_BASTION.get().defaultBlockState())) {
            HiveWorldState.get(level).recordChunk(level, targetPos);
        }
    }

    static void growSpire(ServerLevel level, BlockPos source, RandomSource random) {
        if (!isGrowthEnabled(level) || random.nextInt(6) != 0
                || !isClearOfPlayers(level, source, HiveConfig.PLAYER_SAFE_RADIUS.get())) return;
        int segments = 0;
        BlockPos cursor = source;
        while (segments < 8 && level.hasChunkAt(cursor)
                && level.getBlockState(cursor).is(HiveMod.HIVE_SPIRE.get())) {
            segments++;
            cursor = cursor.below();
        }
        if (segments >= 8) return;
        BlockPos targetPos = source.above();
        if (!level.hasChunkAt(targetPos) || !isClearOfPlayers(level, targetPos, HiveConfig.PLAYER_SAFE_RADIUS.get())
                || !level.getBlockState(targetPos).isAir() || !level.getFluidState(targetPos).isEmpty()
                || level.getBlockEntity(targetPos) != null) return;
        if (level.setBlockAndUpdate(targetPos, HiveMod.HIVE_SPIRE.get().defaultBlockState())) {
            HiveWorldState.get(level).recordChunk(level, targetPos);
        }
    }
}
