package com.gonduner.hive;

import net.minecraft.client.model.HierarchicalModel;
import net.minecraft.client.model.geom.ModelLayerLocation;
import net.minecraft.client.model.geom.ModelPart;
import net.minecraft.client.model.geom.PartPose;
import net.minecraft.client.model.geom.builders.CubeListBuilder;
import net.minecraft.client.model.geom.builders.LayerDefinition;
import net.minecraft.client.model.geom.builders.MeshDefinition;
import net.minecraft.client.model.geom.builders.PartDefinition;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.util.Mth;

public final class HiveCrawlerModel extends HierarchicalModel<HiveCrawlerEntity> {
    public static final ModelLayerLocation LAYER_LOCATION =
            new ModelLayerLocation(ResourceLocation.fromNamespaceAndPath(HiveMod.MOD_ID, "hive_crawler"), "main");

    private final ModelPart root;
    private final ModelPart head;
    private final ModelPart frontLeft;
    private final ModelPart frontRight;
    private final ModelPart midLeft;
    private final ModelPart midRight;
    private final ModelPart rearLeft;
    private final ModelPart rearRight;
    private final ModelPart tendrilLeft;
    private final ModelPart tendrilRight;

    public HiveCrawlerModel(ModelPart root) {
        this.root = root;
        this.head = root.getChild("head");
        this.frontLeft = root.getChild("front_left");
        this.frontRight = root.getChild("front_right");
        this.midLeft = root.getChild("mid_left");
        this.midRight = root.getChild("mid_right");
        this.rearLeft = root.getChild("rear_left");
        this.rearRight = root.getChild("rear_right");
        this.tendrilLeft = root.getChild("tendril_left");
        this.tendrilRight = root.getChild("tendril_right");
    }

    public static LayerDefinition createBodyLayer() {
        MeshDefinition mesh = new MeshDefinition();
        PartDefinition root = mesh.getRoot();

        root.addOrReplaceChild("abdomen",
                CubeListBuilder.create().texOffs(0, 0).addBox(-4.0F, -2.0F, -5.0F, 8.0F, 5.0F, 11.0F),
                PartPose.offset(0.0F, 17.0F, 1.0F));
        root.addOrReplaceChild("head",
                CubeListBuilder.create().texOffs(0, 17).addBox(-3.0F, -2.0F, -4.0F, 6.0F, 4.0F, 5.0F),
                PartPose.offset(0.0F, 16.0F, -5.0F));

        root.addOrReplaceChild("front_left",
                CubeListBuilder.create().texOffs(24, 17).addBox(-1.0F, 0.0F, -1.0F, 2.0F, 9.0F, 2.0F),
                PartPose.offset(3.0F, 17.0F, -3.0F));
        root.addOrReplaceChild("front_right",
                CubeListBuilder.create().texOffs(24, 17).mirror().addBox(-1.0F, 0.0F, -1.0F, 2.0F, 9.0F, 2.0F),
                PartPose.offset(-3.0F, 17.0F, -3.0F));
        root.addOrReplaceChild("mid_left",
                CubeListBuilder.create().texOffs(32, 17).addBox(-1.0F, 0.0F, -1.0F, 2.0F, 10.0F, 2.0F),
                PartPose.offset(4.0F, 17.0F, 1.0F));
        root.addOrReplaceChild("mid_right",
                CubeListBuilder.create().texOffs(32, 17).mirror().addBox(-1.0F, 0.0F, -1.0F, 2.0F, 10.0F, 2.0F),
                PartPose.offset(-4.0F, 17.0F, 1.0F));
        root.addOrReplaceChild("rear_left",
                CubeListBuilder.create().texOffs(40, 17).addBox(-1.0F, 0.0F, -1.0F, 2.0F, 9.0F, 2.0F),
                PartPose.offset(3.0F, 17.0F, 5.0F));
        root.addOrReplaceChild("rear_right",
                CubeListBuilder.create().texOffs(40, 17).mirror().addBox(-1.0F, 0.0F, -1.0F, 2.0F, 9.0F, 2.0F),
                PartPose.offset(-3.0F, 17.0F, 5.0F));

        root.addOrReplaceChild("tendril_left",
                CubeListBuilder.create().texOffs(48, 0).addBox(-0.5F, -0.5F, -3.0F, 1.0F, 1.0F, 5.0F),
                PartPose.offset(2.0F, 16.0F, -8.0F));
        root.addOrReplaceChild("tendril_right",
                CubeListBuilder.create().texOffs(48, 0).mirror().addBox(-0.5F, -0.5F, -3.0F, 1.0F, 1.0F, 5.0F),
                PartPose.offset(-2.0F, 16.0F, -8.0F));

        return LayerDefinition.create(mesh, 64, 32);
    }

    @Override
    public ModelPart root() {
        return root;
    }

    @Override
    public void setupAnim(HiveCrawlerEntity entity, float limbSwing, float limbSwingAmount,
                          float ageInTicks, float netHeadYaw, float headPitch) {
        head.yRot = netHeadYaw * Mth.DEG_TO_RAD;
        head.xRot = headPitch * Mth.DEG_TO_RAD;
        float swing = Mth.cos(limbSwing * 0.72F) * 0.72F * limbSwingAmount;
        frontLeft.zRot = swing;
        midLeft.zRot = -swing;
        rearLeft.zRot = swing;
        frontRight.zRot = -swing;
        midRight.zRot = swing;
        rearRight.zRot = -swing;
        tendrilLeft.yRot = Mth.sin(ageInTicks * 0.16F) * 0.22F;
        tendrilRight.yRot = -tendrilLeft.yRot;
    }
}
