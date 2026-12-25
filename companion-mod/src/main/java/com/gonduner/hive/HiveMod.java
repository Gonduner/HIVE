package com.gonduner.hive;

import net.minecraft.core.registries.Registries;
import net.minecraft.network.chat.Component;
import net.minecraft.world.item.BlockItem;
import net.minecraft.world.item.CreativeModeTab;
import net.minecraft.world.item.Item;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.SoundType;
import net.minecraft.world.level.block.state.BlockBehaviour;
import net.minecraft.world.level.material.MapColor;
import net.neoforged.bus.api.IEventBus;
import net.neoforged.fml.common.Mod;
import net.neoforged.neoforge.registries.DeferredBlock;
import net.neoforged.neoforge.registries.DeferredItem;
import net.neoforged.neoforge.registries.DeferredRegister;

@Mod(HiveMod.MOD_ID)
public final class HiveMod {
    public static final String MOD_ID = "hive";

    public static final DeferredRegister.Blocks BLOCKS =
            DeferredRegister.createBlocks(MOD_ID);
    public static final DeferredRegister.Items ITEMS =
            DeferredRegister.createItems(MOD_ID);
    public static final DeferredRegister<CreativeModeTab> CREATIVE_TABS =
            DeferredRegister.create(Registries.CREATIVE_MODE_TAB, MOD_ID);

    public static final DeferredBlock<Block> HIVE_BIOMASS = BLOCKS.registerBlock(
            "hive_biomass",
            HiveBiomassBlock::new,
            BlockBehaviour.Properties.of()
                    .mapColor(MapColor.COLOR_BLACK)
                    .strength(2.0F, 6.0F)
                    .sound(SoundType.SCULK)
                    .lightLevel(state -> 2)
                    .randomTicks()
    );

    public static final DeferredBlock<Block> HIVE_CORE = BLOCKS.registerBlock(
            "hive_core",
            HiveCoreBlock::new,
            BlockBehaviour.Properties.of()
                    .mapColor(MapColor.COLOR_BLACK)
                    .strength(5.0F, 12.0F)
                    .sound(SoundType.SCULK)
                    .lightLevel(state -> 6)
                    .randomTicks()
    );

    public static final DeferredItem<BlockItem> HIVE_BIOMASS_ITEM =
            ITEMS.registerSimpleBlockItem("hive_biomass", HIVE_BIOMASS);
    public static final DeferredItem<BlockItem> HIVE_CORE_ITEM =
            ITEMS.registerSimpleBlockItem("hive_core", HIVE_CORE);

    public static final net.neoforged.neoforge.registries.DeferredHolder<CreativeModeTab, CreativeModeTab> HIVE_TAB =
            CREATIVE_TABS.register("hive", () -> CreativeModeTab.builder()
                    .title(Component.translatable("itemGroup.hive"))
                    .icon(() -> HIVE_CORE_ITEM.get().getDefaultInstance())
                    .displayItems((parameters, output) -> {
                        output.accept(HIVE_BIOMASS_ITEM.get());
                        output.accept(HIVE_CORE_ITEM.get());
                    })
                    .build());

    public HiveMod(IEventBus modEventBus) {
        BLOCKS.register(modEventBus);
        ITEMS.register(modEventBus);
        CREATIVE_TABS.register(modEventBus);
    }
}
