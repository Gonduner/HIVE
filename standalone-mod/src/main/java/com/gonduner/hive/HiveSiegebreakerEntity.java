package com.gonduner.hive;

import net.minecraft.server.level.ServerLevel;
import net.minecraft.world.entity.EntityType;
import net.minecraft.world.entity.ai.attributes.AttributeSupplier;
import net.minecraft.world.entity.ai.attributes.Attributes;
import net.minecraft.world.effect.MobEffectInstance;
import net.minecraft.world.effect.MobEffects;
import net.minecraft.world.entity.monster.Monster;
import net.minecraft.world.level.Level;

/**
 * Heavy siege organism built to break dense Spore fronts and protect advancing HIVE Cores.
 * Its pulse is deliberately restricted to living Spore-namespace mobs.
 */
public final class HiveSiegebreakerEntity extends HiveCrawlerEntity {
    public HiveSiegebreakerEntity(EntityType<? extends HiveCrawlerEntity> type, Level level) {
        super(type, level);
        this.xpReward = 12;
    }

    public static AttributeSupplier.Builder createSiegebreakerAttributes() {
        return Monster.createMonsterAttributes()
                .add(Attributes.MAX_HEALTH, 76.0D)
                .add(Attributes.MOVEMENT_SPEED, 0.22D)
                .add(Attributes.ATTACK_DAMAGE, 13.0D)
                .add(Attributes.ARMOR, 12.0D)
                .add(Attributes.FOLLOW_RANGE, 64.0D)
                .add(Attributes.KNOCKBACK_RESISTANCE, 0.82D);
    }

    @Override
    public void tick() {
        super.tick();
        if (level().isClientSide || !(level() instanceof ServerLevel serverLevel)
                || !HiveGrowth.isGrowthEnabled(serverLevel)) return;

        if (tickCount % 90 == 0 && getTarget() != null && HiveGrowth.isSporeMob(getTarget())) {
            HiveGrowth.pulseSporeHostiles(serverLevel, blockPosition(), 6.0F, 8, 120);
        }

        // Proto Hiveminds gain Resistance below half health unless they have Weakness.
        // A Siege Breaker suppresses that defensive phase while it is actually nearby.
        if (tickCount % 40 == 0 && getTarget() != null
                && HiveGrowth.isSporeProtoHivemindType(getTarget())
                && !HiveWorldState.get(serverLevel).isWardProtected(serverLevel, getTarget().blockPosition())
                && distanceToSqr(getTarget()) <= 64.0D * 64.0D) {
            getTarget().addEffect(new MobEffectInstance(MobEffects.WEAKNESS, 100, 0));
        }
    }
}
