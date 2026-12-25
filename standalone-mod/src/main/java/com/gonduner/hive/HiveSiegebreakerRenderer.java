package com.gonduner.hive;

import com.mojang.blaze3d.vertex.PoseStack;
import net.minecraft.client.renderer.entity.EntityRendererProvider;
import net.minecraft.client.renderer.entity.MobRenderer;
import net.minecraft.resources.ResourceLocation;

public final class HiveSiegebreakerRenderer extends MobRenderer<HiveSiegebreakerEntity, HiveCrawlerModel<HiveSiegebreakerEntity>> {
    private static final ResourceLocation TEXTURE =
            ResourceLocation.fromNamespaceAndPath(HiveMod.MOD_ID, "textures/entity/hive_siegebreaker.png");

    public HiveSiegebreakerRenderer(EntityRendererProvider.Context context) {
        super(context, new HiveCrawlerModel<HiveSiegebreakerEntity>(
                context.bakeLayer(HiveCrawlerModel.LAYER_LOCATION)), 0.72F);
    }

    @Override
    protected void scale(HiveSiegebreakerEntity entity, PoseStack poseStack, float partialTickTime) {
        poseStack.scale(1.58F, 1.58F, 1.58F);
    }

    @Override
    public ResourceLocation getTextureLocation(HiveSiegebreakerEntity entity) {
        return TEXTURE;
    }
}
