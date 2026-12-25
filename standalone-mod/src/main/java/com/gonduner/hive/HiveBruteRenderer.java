package com.gonduner.hive;

import com.mojang.blaze3d.vertex.PoseStack;
import net.minecraft.client.renderer.entity.EntityRendererProvider;
import net.minecraft.client.renderer.entity.MobRenderer;
import net.minecraft.resources.ResourceLocation;

public final class HiveBruteRenderer extends MobRenderer<HiveBruteEntity, HiveCrawlerModel<HiveBruteEntity>> {
    private static final ResourceLocation TEXTURE =
            ResourceLocation.fromNamespaceAndPath(HiveMod.MOD_ID, "textures/entity/hive_brute.png");

    public HiveBruteRenderer(EntityRendererProvider.Context context) {
        super(context, new HiveCrawlerModel<HiveBruteEntity>(context.bakeLayer(HiveCrawlerModel.LAYER_LOCATION)), 0.55F);
    }

    @Override
    protected void scale(HiveBruteEntity entity, PoseStack poseStack, float partialTickTime) {
        poseStack.scale(1.38F, 1.38F, 1.38F);
    }

    @Override
    public ResourceLocation getTextureLocation(HiveBruteEntity entity) {
        return TEXTURE;
    }
}
