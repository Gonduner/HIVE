package com.gonduner.hive;

import java.util.List;

import net.minecraft.commands.Commands;
import net.minecraft.commands.arguments.EntityArgument;
import net.minecraft.core.BlockPos;
import net.minecraft.core.registries.Registries;
import net.minecraft.network.chat.Component;
import net.minecraft.server.level.ServerLevel;
import net.minecraft.world.item.BlockItem;
import net.minecraft.world.item.CreativeModeTab;
import net.minecraft.world.item.Item;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.SoundType;
import net.minecraft.world.level.block.state.BlockBehaviour;
import net.minecraft.world.level.material.MapColor;
import net.minecraft.world.level.material.PushReaction;
import net.neoforged.bus.api.IEventBus;
import net.neoforged.fml.ModLoadingContext;
import net.neoforged.fml.config.ModConfig;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.RegisterCommandsEvent;
import net.neoforged.neoforge.event.entity.EntityAttributeCreationEvent;
import net.neoforged.neoforge.registries.DeferredBlock;
import net.neoforged.neoforge.registries.DeferredItem;
import net.neoforged.neoforge.registries.DeferredRegister;

@Mod(HiveMod.MOD_ID)
public final class HiveMod {
    public static final String MOD_ID = "hive";

    public static final DeferredRegister.Blocks BLOCKS = DeferredRegister.createBlocks(MOD_ID);
    public static final DeferredRegister.Items ITEMS = DeferredRegister.createItems(MOD_ID);
    public static final DeferredRegister<CreativeModeTab> CREATIVE_TABS =
            DeferredRegister.create(Registries.CREATIVE_MODE_TAB, MOD_ID);

    public static final DeferredBlock<Block> HIVE_BIOMASS = BLOCKS.registerBlock(
            "hive_biomass", HiveBiomassBlock::new,
            BlockBehaviour.Properties.of().mapColor(MapColor.COLOR_BLACK).strength(2.0F, 6.0F)
                    .sound(SoundType.SCULK).lightLevel(state -> 2).randomTicks());
    public static final DeferredBlock<Block> HIVE_CORE = BLOCKS.registerBlock(
            "hive_core", HiveCoreBlock::new,
            BlockBehaviour.Properties.of().mapColor(MapColor.COLOR_BLACK).strength(5.0F, 12.0F)
                    .sound(SoundType.SCULK).lightLevel(state -> 7).randomTicks());
    public static final DeferredBlock<Block> HIVE_VEIN = BLOCKS.registerBlock(
            "hive_vein", HiveVeinBlock::new,
            BlockBehaviour.Properties.of().mapColor(MapColor.COLOR_BLACK).strength(3.5F, 9.0F)
                    .sound(SoundType.DEEPSLATE).lightLevel(state -> 2).randomTicks());
    public static final DeferredBlock<Block> HIVE_BLIGHT = BLOCKS.registerBlock(
            "hive_blight", HiveBlightBlock::new,
            BlockBehaviour.Properties.of().mapColor(MapColor.COLOR_PURPLE).strength(3.0F, 8.0F)
                    .sound(SoundType.SCULK).lightLevel(state -> 3).randomTicks());
    public static final DeferredBlock<Block> HIVE_CABLE = BLOCKS.registerBlock(
            "hive_cable", HiveCableBlock::new,
            BlockBehaviour.Properties.of().mapColor(MapColor.COLOR_BLACK).strength(0.8F, 2.0F)
                    .sound(SoundType.CHAIN).noCollission().noOcclusion().lightLevel(state -> 2).randomTicks());
    public static final DeferredBlock<Block> HIVE_NEST = BLOCKS.registerBlock(
            "hive_nest", HiveNestBlock::new,
            BlockBehaviour.Properties.of().mapColor(MapColor.COLOR_BLACK).strength(4.0F, 10.0F)
                    .sound(SoundType.SCULK).lightLevel(state -> 5).randomTicks());
    public static final DeferredBlock<Block> HIVE_CARAPACE = BLOCKS.registerBlock(
            "hive_carapace", Block::new,
            BlockBehaviour.Properties.of().mapColor(MapColor.COLOR_BLACK).strength(6.0F, 16.0F)
                    .sound(SoundType.NETHERITE_BLOCK).lightLevel(state -> 1));
    public static final DeferredBlock<Block> HIVE_CONTROL_PORT = BLOCKS.registerBlock(
            "hive_control_port", HiveControlPortBlock::new,
            BlockBehaviour.Properties.of().mapColor(MapColor.COLOR_BLACK).strength(4.0F, 10.0F)
                    .sound(SoundType.METAL));
    public static final DeferredBlock<Block> HIVE_SPIRE = BLOCKS.registerBlock(
            "hive_spire", HiveSpireBlock::new,
            BlockBehaviour.Properties.of().mapColor(MapColor.COLOR_BLACK).strength(5.0F, 14.0F)
                    .sound(SoundType.SCULK).lightLevel(state -> 9).randomTicks());
    public static final DeferredBlock<Block> HIVE_BASTION = BLOCKS.registerBlock(
            "hive_bastion", HiveBastionBlock::new,
            BlockBehaviour.Properties.of().mapColor(MapColor.COLOR_BLACK).strength(8.0F, 24.0F)
                    .sound(SoundType.NETHERITE_BLOCK).lightLevel(state -> 8).randomTicks());
    public static final DeferredBlock<Block> HIVE_NULLFIELD_ANCHOR = BLOCKS.registerBlock(
            "hive_nullfield_anchor", HiveNullfieldAnchorBlock::new,
            BlockBehaviour.Properties.of().mapColor(MapColor.COLOR_BLACK).strength(50.0F, 1200.0F)
                    .sound(SoundType.METAL).lightLevel(state -> 10).pushReaction(PushReaction.BLOCK));

    public static final DeferredItem<BlockItem> HIVE_BIOMASS_ITEM = ITEMS.registerSimpleBlockItem("hive_biomass", HIVE_BIOMASS);
    public static final DeferredItem<BlockItem> HIVE_CORE_ITEM = ITEMS.registerSimpleBlockItem("hive_core", HIVE_CORE);
    public static final DeferredItem<BlockItem> HIVE_BLIGHT_ITEM = ITEMS.registerSimpleBlockItem("hive_blight", HIVE_BLIGHT);
    public static final DeferredItem<BlockItem> HIVE_VEIN_ITEM = ITEMS.registerSimpleBlockItem("hive_vein", HIVE_VEIN);
    public static final DeferredItem<BlockItem> HIVE_CABLE_ITEM = ITEMS.registerSimpleBlockItem("hive_cable", HIVE_CABLE);
    public static final DeferredItem<BlockItem> HIVE_NEST_ITEM = ITEMS.registerSimpleBlockItem("hive_nest", HIVE_NEST);
    public static final DeferredItem<BlockItem> HIVE_CARAPACE_ITEM = ITEMS.registerSimpleBlockItem("hive_carapace", HIVE_CARAPACE);
    public static final DeferredItem<BlockItem> HIVE_CONTROL_PORT_ITEM = ITEMS.registerSimpleBlockItem("hive_control_port", HIVE_CONTROL_PORT);
    public static final DeferredItem<BlockItem> HIVE_SPIRE_ITEM = ITEMS.registerSimpleBlockItem("hive_spire", HIVE_SPIRE);
    public static final DeferredItem<BlockItem> HIVE_BASTION_ITEM = ITEMS.registerSimpleBlockItem("hive_bastion", HIVE_BASTION);
    public static final DeferredItem<BlockItem> HIVE_NULLFIELD_ANCHOR_ITEM =
            ITEMS.registerSimpleBlockItem("hive_nullfield_anchor", HIVE_NULLFIELD_ANCHOR);
    public static final DeferredItem<Item> HIVE_ICHOR_ITEM =
            ITEMS.register("hive_ichor", () -> new Item(new Item.Properties()));

    public static final net.neoforged.neoforge.registries.DeferredHolder<CreativeModeTab, CreativeModeTab> HIVE_TAB =
            CREATIVE_TABS.register("hive", () -> CreativeModeTab.builder()
                    .title(Component.translatable("itemGroup.hive"))
                    .icon(() -> HIVE_CORE_ITEM.get().getDefaultInstance())
                    .displayItems((parameters, output) -> {
                        output.accept(HIVE_BIOMASS_ITEM.get());
                        output.accept(HIVE_CORE_ITEM.get());
                        output.accept(HIVE_BLIGHT_ITEM.get());
                        output.accept(HIVE_VEIN_ITEM.get());
                        output.accept(HIVE_CABLE_ITEM.get());
                        output.accept(HIVE_NEST_ITEM.get());
                        output.accept(HIVE_CARAPACE_ITEM.get());
                        output.accept(HIVE_CONTROL_PORT_ITEM.get());
                        output.accept(HIVE_SPIRE_ITEM.get());
                        output.accept(HIVE_BASTION_ITEM.get());
                        output.accept(HIVE_NULLFIELD_ANCHOR_ITEM.get());
                        output.accept(HIVE_ICHOR_ITEM.get());
                    }).build());

    public HiveMod(IEventBus modEventBus) {
        ModLoadingContext.get().getActiveContainer().registerConfig(ModConfig.Type.SERVER, HiveConfig.SPEC);
        BLOCKS.register(modEventBus);
        ITEMS.register(modEventBus);
        CREATIVE_TABS.register(modEventBus);
        HiveEntities.ENTITY_TYPES.register(modEventBus);
        modEventBus.addListener(this::registerEntityAttributes);
        NeoForge.EVENT_BUS.addListener(this::registerCommands);
        NeoForge.EVENT_BUS.addListener(HiveNullfieldAnchorBlock::onPlayerBreak);
        NeoForge.EVENT_BUS.addListener(HiveWorldInfection::onServerTick);
        NeoForge.EVENT_BUS.addListener(HiveColonySiege::onServerTick);
        NeoForge.EVENT_BUS.addListener(HiveColonySiege::onLivingDeath);
    }

    private void registerEntityAttributes(EntityAttributeCreationEvent event) {
        event.put(HiveEntities.HIVE_CRAWLER.get(), HiveCrawlerEntity.createAttributes().build());
        event.put(HiveEntities.HIVE_BRUTE.get(), HiveBruteEntity.createBruteAttributes().build());
        event.put(HiveEntities.HIVE_REAPER.get(), HiveReaperEntity.createReaperAttributes().build());
        event.put(HiveEntities.HIVE_SIEGEBREAKER.get(),
                HiveSiegebreakerEntity.createSiegebreakerAttributes().build());
    }

    private void registerCommands(RegisterCommandsEvent event) {
        event.getDispatcher().register(Commands.literal("hive")
                .requires(source -> source.hasPermission(2))
                .then(Commands.literal("help").executes(context -> {
                    var source = context.getSource();
                    for (String line : List.of(
                            "/hive infection start|stop|status|list",
                            "/hive growth pause|resume|status",
                            "/hive whitelist add|remove <online player>|list|clear",
                            "/hive owner set|clear <online player>",
                            "/hive ward status|list",
                            "/hive territory status|list",
                            "/hive siege status",
                            "/hive spore audit|scan",
                            "/hive spawn crawler|reaper|brute|siegebreaker")) {
                        source.sendSuccess(() -> Component.literal(line), false);
                    }
                    return 1;
                }))
                .then(Commands.literal("growth")
                        .then(Commands.literal("pause").executes(context -> {
                            HiveWorldState.get(context.getSource().getServer()).setGrowthPaused(true);
                            context.getSource().sendSuccess(
                                    () -> Component.literal("HIVE growth, nesting, infection and organism AI PAUSED."), true);
                            return 1;
                        }))
                        .then(Commands.literal("resume").executes(context -> {
                            HiveWorldState.get(context.getSource().getServer()).setGrowthPaused(false);
                            context.getSource().sendSuccess(
                                    () -> Component.literal("HIVE growth, nesting, infection and organism AI RESUMED."), true);
                            return 1;
                        }))
                        .then(Commands.literal("status").executes(context -> {
                            HiveWorldState state = HiveWorldState.get(context.getSource().getServer());
                            boolean active = !state.isGrowthPaused();
                            context.getSource().sendSuccess(
                                    () -> Component.literal("HIVE natural systems: " + (active ? "ACTIVE" : "PAUSED")
                                            + (state.isRedstoneStopped() ? " (redstone emergency stop active)" : "")), false);
                            return active ? 1 : 0;
                        })))
                .then(Commands.literal("whitelist")
                        .then(Commands.literal("add")
                                .then(Commands.argument("player", EntityArgument.player()).executes(context -> {
                                    var player = EntityArgument.getPlayer(context, "player");
                                    HiveWorldState state = HiveWorldState.get(context.getSource().getServer());
                                    state.addWhitelistedPlayer(player.getStringUUID(), player.getGameProfile().getName());
                                    context.getSource().sendSuccess(
                                            () -> Component.literal(player.getGameProfile().getName()
                                                    + " is now whitelisted. HIVE will not target this UUID."), true);
                                    return 1;
                                })))
                        .then(Commands.literal("remove")
                                .then(Commands.argument("player", EntityArgument.player()).executes(context -> {
                                    var player = EntityArgument.getPlayer(context, "player");
                                    boolean removed = HiveWorldState.get(context.getSource().getServer())
                                            .removeWhitelistedPlayer(player.getStringUUID());
                                    context.getSource().sendSuccess(
                                            () -> Component.literal(removed
                                                    ? player.getGameProfile().getName() + " removed from the HIVE whitelist."
                                                    : player.getGameProfile().getName() + " was not whitelisted."), true);
                                    return removed ? 1 : 0;
                                })))
                        .then(Commands.literal("list").executes(context -> {
                            var source = context.getSource();
                            List<HiveWorldState.WhitelistEntry> entries =
                                    HiveWorldState.get(source.getServer()).getWhitelistEntries();
                            source.sendSuccess(() -> Component.literal("HIVE whitelist (" + entries.size() + "):"), false);
                            for (HiveWorldState.WhitelistEntry entry : entries) {
                                source.sendSuccess(() -> Component.literal(entry.name() + " — " + entry.uuid()), false);
                            }
                            if (entries.isEmpty()) {
                                source.sendSuccess(() -> Component.literal("Empty: all players are hostile targets outside Nullfield areas."), false);
                            }
                            return entries.size();
                        }))
                        .then(Commands.literal("clear").executes(context -> {
                            HiveWorldState.get(context.getSource().getServer()).clearWhitelist();
                            context.getSource().sendSuccess(
                                    () -> Component.literal("HIVE whitelist and legacy owner cleared. All players are now hostile targets outside Nullfields."),
                                    true);
                            return 1;
                        })))
                .then(Commands.literal("owner")
                        .then(Commands.literal("set")
                                .then(Commands.argument("player", EntityArgument.player()).executes(context -> {
                                    var player = EntityArgument.getPlayer(context, "player");
                                    HiveWorldState.get(context.getSource().getServer()).setOwnerUuid(player.getStringUUID());
                                    context.getSource().sendSuccess(
                                            () -> Component.literal("Legacy protected owner set to "
                                                    + player.getGameProfile().getName() + ". This player is excluded from HIVE targeting."), true);
                                    return 1;
                                })))
                        .then(Commands.literal("clear").executes(context -> {
                            HiveWorldState.get(context.getSource().getServer()).setOwnerUuid("");
                            context.getSource().sendSuccess(
                                    () -> Component.literal("Legacy owner cleared. Explicit whitelist entries remain; all other players are hostile."),
                                    true);
                            return 1;
                        })))
                .then(Commands.literal("ward")
                        .then(Commands.literal("status").executes(context -> {
                            var source = context.getSource();
                            HiveWorldState state = HiveWorldState.get(source.getServer());
                            boolean protectedHere = state.isWardProtected(source.getLevel(),
                                    BlockPos.containing(source.getPosition()));
                            source.sendSuccess(() -> Component.literal("Nullfield Anchors: "
                                    + state.getProtectionWardCount() + " placed; your current location is "
                                    + (protectedHere ? "inside a protected 3x3 chunk area." : "not inside a protected area.")), false);
                            return protectedHere ? 1 : 0;
                        }))
                        .then(Commands.literal("list").executes(context -> {
                            var source = context.getSource();
                            List<HiveWorldState.ProtectionWard> wards =
                                    HiveWorldState.get(source.getServer()).getProtectionWards();
                            source.sendSuccess(() -> Component.literal("Nullfield Anchors (" + wards.size() + "):"), false);
                            for (HiveWorldState.ProtectionWard ward : wards) {
                                source.sendSuccess(() -> Component.literal(
                                        ward.ownerName() + " — " + ward.dimension() + " block "
                                                + ward.x() + " " + ward.y() + " " + ward.z()
                                                + " — centre chunk " + (ward.x() >> 4) + ", " + (ward.z() >> 4)), false);
                            }
                            return wards.size();
                        })))
                .then(Commands.literal("spawn")
                        .then(Commands.literal("crawler").executes(context -> {
                            var source = context.getSource();
                            ServerLevel level = source.getLevel();
                            BlockPos spawnPos = BlockPos.containing(source.getPosition()).above();
                            HiveCrawlerEntity crawler = HiveEntities.HIVE_CRAWLER.get().create(level);
                            if (crawler == null || !level.getBlockState(spawnPos).isAir()) return 0;
                            crawler.moveTo(spawnPos.getX() + 0.5D, spawnPos.getY(), spawnPos.getZ() + 0.5D, 0.0F, 0.0F);
                            boolean added = level.addFreshEntity(crawler);
                            if (added) {
                                source.sendSuccess(() -> Component.literal("HIVE Crawler spawned."), true);
                                return 1;
                            }
                            return 0;
                        }))
                        .then(Commands.literal("reaper").executes(context -> {
                            var source = context.getSource();
                            ServerLevel level = source.getLevel();
                            BlockPos spawnPos = BlockPos.containing(source.getPosition()).above();
                            HiveReaperEntity reaper = HiveEntities.HIVE_REAPER.get().create(level);
                            if (reaper == null || !level.getBlockState(spawnPos).isAir()) return 0;
                            reaper.moveTo(spawnPos.getX() + 0.5D, spawnPos.getY(), spawnPos.getZ() + 0.5D, 0.0F, 0.0F);
                            boolean added = level.addFreshEntity(reaper);
                            if (added) {
                                source.sendSuccess(() -> Component.literal("HIVE Reaper spawned."), true);
                                return 1;
                            }
                            return 0;
                        }))
                        .then(Commands.literal("siegebreaker").executes(context -> {
                            var source = context.getSource();
                            ServerLevel level = source.getLevel();
                            BlockPos spawnPos = BlockPos.containing(source.getPosition()).above();
                            HiveSiegebreakerEntity breaker = HiveEntities.HIVE_SIEGEBREAKER.get().create(level);
                            if (breaker == null || !level.getBlockState(spawnPos).isAir()) return 0;
                            breaker.moveTo(spawnPos.getX() + 0.5D, spawnPos.getY(), spawnPos.getZ() + 0.5D, 0.0F, 0.0F);
                            boolean added = level.addFreshEntity(breaker);
                            if (added) {
                                source.sendSuccess(() -> Component.literal("HIVE Siege Breaker spawned."), true);
                                return 1;
                            }
                            return 0;
                        }))
                        .then(Commands.literal("brute").executes(context -> {
                            var source = context.getSource();
                            ServerLevel level = source.getLevel();
                            BlockPos spawnPos = BlockPos.containing(source.getPosition()).above();
                            HiveBruteEntity brute = HiveEntities.HIVE_BRUTE.get().create(level);
                            if (brute == null || !level.getBlockState(spawnPos).isAir()) return 0;
                            brute.moveTo(spawnPos.getX() + 0.5D, spawnPos.getY(), spawnPos.getZ() + 0.5D, 0.0F, 0.0F);
                            boolean added = level.addFreshEntity(brute);
                            if (added) {
                                source.sendSuccess(() -> Component.literal("HIVE Brute spawned."), true);
                                return 1;
                            }
                            return 0;
                        })))
                .then(Commands.literal("territory")
                        .then(Commands.literal("status").executes(context -> {
                            HiveWorldState state = HiveWorldState.get(context.getSource().getServer());
                            context.getSource().sendSuccess(() -> Component.literal(
                                    "HIVE has recorded " + state.getInfectedChunkCount()
                                            + " infected/active chunk coordinates; " + state.getSeededChunkCount()
                                            + " chunks already checked for a natural seed; "
                                            + state.getProtectionWardCount() + " Nullfield Anchors."), false);
                            return state.getInfectedChunkCount();
                        }))
                        .then(Commands.literal("list").executes(context -> {
                            List<String> chunks = HiveWorldState.get(context.getSource().getServer()).getInfectedChunks();
                            int count = Math.min(20, chunks.size());
                            String preview = String.join("; ", chunks.subList(0, count));
                            context.getSource().sendSuccess(() -> Component.literal(
                                    "Recorded infected chunks (" + count + "/" + chunks.size() + "): "
                                            + (preview.isEmpty() ? "none" : preview)), false);
                            return count;
                        })))
                .then(Commands.literal("siege")
                        .then(Commands.literal("status").executes(context -> {
                            int sites = HiveWorldState.get(context.getSource().getServer()).getReclaimedColonySiteCount();
                            context.getSource().sendSuccess(() -> Component.literal(
                                    "Saved Spore colony reclamation sites: " + sites + "."), false);
                            return sites;
                        })))
                .then(Commands.literal("spore")
                        .then(Commands.literal("audit").executes(context -> {
                            List<String> missing = HiveGrowth.missingSporeTargets();
                            int total = HiveGrowth.sporeTargetCount();
                            int found = total - missing.size();
                            context.getSource().sendSuccess(() -> Component.literal(
                                    "Spore target audit: " + found + "/" + total + " configured block IDs are registered."), false);
                            if (!missing.isEmpty()) {
                                String preview = String.join(", ", missing.subList(0, Math.min(12, missing.size())));
                                context.getSource().sendSuccess(() -> Component.literal(
                                        "Missing IDs (first 12): " + preview), false);
                            }
                            return found;
                        }))
                        .then(Commands.literal("scan").executes(context -> {
                            var source = context.getSource();
                            List<String> report = HiveGrowth.sporeThreatReport(
                                    source.getLevel(), BlockPos.containing(source.getPosition()), 96);
                            for (String line : report) {
                                source.sendSuccess(() -> Component.literal(line), false);
                            }
                            return 1;
                        })))
                .then(Commands.literal("infection")
                        .then(Commands.literal("start").executes(context -> {
                            HiveWorldState.get(context.getSource().getServer()).setSeedingPaused(false);
                            context.getSource().sendSuccess(
                                    () -> Component.literal("Autonomous HIVE world seeding enabled (subject to server config and growth state)."),
                                    true);
                            return 1;
                        }))
                        .then(Commands.literal("stop").executes(context -> {
                            HiveWorldState.get(context.getSource().getServer()).setSeedingPaused(true);
                            context.getSource().sendSuccess(
                                    () -> Component.literal("New autonomous HIVE seed placement stopped. Existing colonies continue growing."),
                                    true);
                            return 1;
                        }))
                        .then(Commands.literal("status").executes(context -> {
                            HiveWorldState state = HiveWorldState.get(context.getSource().getServer());
                            String enabled = HiveConfig.NATURAL_SEEDING_ENABLED.get() && !state.isSeedingPaused()
                                    ? "enabled" : "disabled";
                            context.getSource().sendSuccess(() -> Component.literal(
                                    "Autonomous world seeding: " + enabled
                                            + "; seeded chunks: " + state.getSeededChunkCount()
                                            + "; infected-growth chunks: " + state.getInfectedChunkCount()), false);
                            return 1;
                        }))
                        .then(Commands.literal("list").executes(context -> {
                            context.getSource().sendSuccess(() -> Component.literal(
                                    "Strains: BIOMASS, CORE, BLIGHT and VEIN. Structures: CABLE, NEST, CARAPACE, SPIRE, BASTION and NULLFIELD ANCHOR. Organisms: CRAWLER, REAPER, BRUTE and SIEGEBREAKER."),
                                    false);
                            return 1;
                        }))));
    }
}
