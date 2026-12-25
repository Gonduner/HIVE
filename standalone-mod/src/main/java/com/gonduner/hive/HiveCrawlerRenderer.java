package com.gonduner.hive;

import net.minecraft.client.renderer.entity.EntityRendererProvider;
import net.minecraft.client.renderer.entity.MobRenderer;
import net.minecraft.resources.ResourceLocation;

public final class HiveCrawlerRenderer extends MobRenderer<HiveCrawlerEntity, HiveCrawlerModel<HiveCrawlerEntity>> {
    private static final ResourceLocation TEXTURE =
            ResourceLocation.fromNamespaceAndPath(HiveMod.MOD_ID, "textures/entity/hive_crawler.png");

    public HiveCrawlerRenderer(EntityRendererProvider.Context context) {
        super(context, new HiveCrawlerModel<HiveCrawlerEntity>(context.bakeLayer(HiveCrawlerModel.LAYER_LOCATION)), 0.35F);
    }

    @Override
    public ResourceLocation getTextureLocation(HiveCrawlerEntity entity) {
        return TEXTURE;
    }
}
