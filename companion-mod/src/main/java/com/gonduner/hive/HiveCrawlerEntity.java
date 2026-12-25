package com.gonduner.hive;

import net.minecraft.server.level.ServerLevel;
import net.minecraft.sounds.SoundEvent;
import net.minecraft.sounds.SoundEvents;
import net.minecraft.world.entity.EntityType;
import net.minecraft.world.entity.LivingEntity;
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

/**
 * First native HIVE organism. It guards nearby growth, hunts hostile monsters,
 * and targets players only after an operator has registered the protected UUID.
 */
public final class HiveCrawlerEntity extends Monster {
    public HiveCrawlerEntity(EntityType<? extends Monster> type, Level level) {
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

        // No player is a valid target until the server owner has been registered.
        this.targetSelector.addGoal(1, new NearestAttackableTargetGoal<>(
                this, Player.class, 10, true, false,
                player -> HiveWorldState.isHostilePlayer(player)));

        // HIVE crawlers also attack rival hostile monsters, including Spore creatures.
        this.targetSelector.addGoal(2, new NearestAttackableTargetGoal<>(
                this, Monster.class, 10, true, false,
                monster -> monster != this && !(monster instanceof HiveCrawlerEntity)));
    }

    @Override
    public boolean canAttack(LivingEntity target) {
        if (target instanceof Player player && !HiveWorldState.isHostilePlayer(player)) {
            return false;
        }
        return super.canAttack(target);
    }

    @Override
    public void tick() {
        // The global emergency pause freezes existing Crawlers as well as preventing
        // new nests/spread. Re-check the saved owner on every tick so changing the
        // whitelist cannot leave a crawler pursuing a player who has just been protected.
        if (!level().isClientSide && level() instanceof ServerLevel serverLevel) {
            boolean paused = !HiveGrowth.isGrowthEnabled(serverLevel);
            setNoAi(paused);
            if (paused) {
                setTarget(null);
                getNavigation().stop();
            } else if (getTarget() instanceof Player player
                    && !HiveWorldState.isHostilePlayer(player)) {
                setTarget(null);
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
