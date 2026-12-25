package com.gonduner.hive;

import net.minecraft.client.renderer.entity.EntityRendererProvider;
import net.minecraft.client.renderer.entity.MobRenderer;
import net.minecraft.resources.ResourceLocation;

public final class HiveReaperRenderer extends MobRenderer<HiveReaperEntity, HiveCrawlerModel<HiveReaperEntity>> {
    private static final ResourceLocation TEXTURE =
            ResourceLocation.fromNamespaceAndPath(HiveMod.MOD_ID, "textures/entity/hive_reaper.png");

    public HiveReaperRenderer(EntityRendererProvider.Context context) {
        super(context, new HiveCrawlerModel<HiveReaperEntity>(context.bakeLayer(HiveCrawlerModel.LAYER_LOCATION)), 0.38F);
    }

    @Override
    public ResourceLocation getTextureLocation(HiveReaperEntity entity) {
        return TEXTURE;
    }
}
