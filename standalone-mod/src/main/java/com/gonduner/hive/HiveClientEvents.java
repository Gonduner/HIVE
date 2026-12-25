package com.gonduner.hive;

import net.neoforged.api.distmarker.Dist;
import net.neoforged.bus.api.SubscribeEvent;
import net.neoforged.fml.common.EventBusSubscriber;
import net.neoforged.neoforge.client.event.EntityRenderersEvent;

@EventBusSubscriber(modid = HiveMod.MOD_ID, bus = EventBusSubscriber.Bus.MOD, value = Dist.CLIENT)
public final class HiveClientEvents {
    private HiveClientEvents() {
    }

    @SubscribeEvent
    public static void registerLayers(EntityRenderersEvent.RegisterLayerDefinitions event) {
        event.registerLayerDefinition(HiveCrawlerModel.LAYER_LOCATION, HiveCrawlerModel::createBodyLayer);
    }

    @SubscribeEvent
    public static void registerRenderers(EntityRenderersEvent.RegisterRenderers event) {
        event.registerEntityRenderer(HiveEntities.HIVE_CRAWLER.get(), HiveCrawlerRenderer::new);
        event.registerEntityRenderer(HiveEntities.HIVE_BRUTE.get(), HiveBruteRenderer::new);
        event.registerEntityRenderer(HiveEntities.HIVE_REAPER.get(), HiveReaperRenderer::new);
        event.registerEntityRenderer(HiveEntities.HIVE_SIEGEBREAKER.get(), HiveSiegebreakerRenderer::new);
    }
}
