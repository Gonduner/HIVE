package com.gonduner.hive;

import net.minecraft.server.level.ServerLevel;
import net.minecraft.sounds.SoundEvent;
import net.minecraft.sounds.SoundEvents;
import net.minecraft.world.entity.EntityType;
import net.minecraft.world.entity.LivingEntity;
import net.minecraft.world.entity.Mob;
import net.minecraft.world.entity.MobCategory;
import net.minecraft.world.entity.ai.attributes.AttributeSupplier;
import net.minecraft.world.entity.ai.attributes.Attributes;
import net.minecraft.world.entity.ai.goal.FloatGoal;
import net.minecraft.world.entity.ai.goal.LookAtPlayerGoal;
import net.minecraft.world.entity.ai.goal.MeleeAttackGoal;
import net.minecraft.world.entity.ai.goal.RandomLookAroundGoal;
import net.minecraft.world.entity.ai.goal.WaterAvoidingRandomStrollGoal;
import net.minecraft.world.entity.ai.goal.target.NearestAttackableTargetGoal;
import net.minecraft.world.entity.monster.Monster;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.level.Level;
import net.minecraft.world.phys.AABB;

public class HiveCrawlerEntity extends Monster {
    public HiveCrawlerEntity(EntityType<? extends HiveCrawlerEntity> type, Level level) {
        super(type, level);
        this.xpReward = 4;
        this.setPersistenceRequired();
    }

    public static AttributeSupplier.Builder createAttributes() {
        return Monster.createMonsterAttributes()
                .add(Attributes.MAX_HEALTH, 22.0D)
                .add(Attributes.MOVEMENT_SPEED, 0.29D)
                .add(Attributes.ATTACK_DAMAGE, 5.0D)
                .add(Attributes.ARMOR, 3.0D)
                .add(Attributes.FOLLOW_RANGE, 28.0D)
                .add(Attributes.KNOCKBACK_RESISTANCE, 0.25D);
    }

    @Override
    protected void registerGoals() {
        this.goalSelector.addGoal(0, new FloatGoal(this));
        this.goalSelector.addGoal(2, new MeleeAttackGoal(this, 1.18D, true));
        this.goalSelector.addGoal(6, new WaterAvoidingRandomStrollGoal(this, 0.78D));
        this.goalSelector.addGoal(7, new LookAtPlayerGoal(this, Player.class, 10.0F));
        this.goalSelector.addGoal(8, new RandomLookAroundGoal(this));
        this.targetSelector.addGoal(1, new NearestAttackableTargetGoal<>(
                this, Mob.class, 10, true, false, HiveGrowth::isSporeCommandNode));
        this.targetSelector.addGoal(2, new NearestAttackableTargetGoal<>(
                this, Mob.class, 10, true, false,
                mob -> HiveGrowth.isSporeMob(mob) && !HiveGrowth.isSporeCommandNode(mob)));
        this.targetSelector.addGoal(3, new NearestAttackableTargetGoal<>(
                this, Player.class, 10, true, false,
                player -> HiveWorldState.isHostilePlayer(player)));
        this.targetSelector.addGoal(4, new NearestAttackableTargetGoal<>(
                this, Mob.class, 10, true, false,
                mob -> mob != this && !(mob instanceof HiveCrawlerEntity)
                        && mob.getType().getCategory() == MobCategory.MONSTER
                        && !HiveGrowth.isSporeMob(mob)));
    }

    @Override
    public boolean canAttack(LivingEntity target) {
        if (target instanceof Player player && !HiveWorldState.isHostilePlayer(player)) return false;
        if (level() instanceof ServerLevel serverLevel
                && HiveWorldState.get(serverLevel).isWardProtected(serverLevel, target.blockPosition())) return false;
        return super.canAttack(target);
    }

    @Override
    public void tick() {
        if (!level().isClientSide && level() instanceof ServerLevel serverLevel) {
            if (HiveWorldState.get(serverLevel).isWardProtected(serverLevel, blockPosition())) {
                setTarget(null);
                getNavigation().stop();
                discard();
                return;
            }
            boolean paused = !HiveGrowth.isGrowthEnabled(serverLevel);
            setNoAi(paused);
            if (paused) {
                setTarget(null);
                getNavigation().stop();
            } else {
                if (getTarget() instanceof Player player && !HiveWorldState.isHostilePlayer(player)
                        || getTarget() != null
                        && HiveWorldState.get(serverLevel).isWardProtected(serverLevel, getTarget().blockPosition())) {
                    setTarget(null);
                }

                // Re-check the command organism every second. This lets assault units
                // abandon distractions and converge on the enemy colony's living brain.
                if (tickCount % 20 == 0
                        && (getTarget() == null || !HiveGrowth.isSporeCommandNode(getTarget()))) {
                    double range = Math.min(64.0D, getAttributeValue(Attributes.FOLLOW_RANGE));
                    AABB searchArea = getBoundingBox().inflate(range);
                    Mob nearestCommand = null;
                    double nearestDistance = Double.MAX_VALUE;
                    for (Mob candidate : level().getEntitiesOfClass(
                            Mob.class, searchArea, HiveGrowth::isSporeCommandNode)) {
                        if (!canAttack(candidate)) continue;
                        double distance = distanceToSqr(candidate);
                        if (distance < nearestDistance) {
                            nearestDistance = distance;
                            nearestCommand = candidate;
                        }
                    }
                    if (nearestCommand != null) setTarget(nearestCommand);
                }
            }
        }
        super.tick();
    }

    @Override
    protected SoundEvent getAmbientSound() {
        return SoundEvents.SILVERFISH_AMBIENT;
    }

    @Override
    protected SoundEvent getHurtSound(net.minecraft.world.damagesource.DamageSource source) {
        return SoundEvents.SILVERFISH_HURT;
    }

    @Override
    protected SoundEvent getDeathSound() {
        return SoundEvents.SILVERFISH_DEATH;
    }
}
