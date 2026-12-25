# HIVE Infection companion mod

NeoForge 1.21.1 companion module for the HIVE colony. It is a real Minecraft mod and is independent of CC:Tweaked at runtime, although the Queen can operate the emergency port through redstone.

## Current registered content

- hive:hive_biomass — slow terrain/Spore creep and a weak hostile-mob aura.
- hive:hive_core — stronger growth anchor; can bud a brood nest and seed cable tendrils.
- hive:hive_blight — specialist anti-Spore strain.
- hive:hive_cable — surface-attached, non-colliding tendril growth.
- hive:hive_nest — slowly produces Crawlers, with a local population cap.
- hive:hive_carapace — heavy dark construction block.
- hive:hive_control_port — redstone emergency pause.
- hive:hive_crawler — native creature with a custom model, melee AI and protected-owner exclusion.

The protected owner UUID and growth-pause state are stored in the Minecraft world save. Set the owner before allowing player hostility:

    /hive owner set @p

Until an owner is registered, Crawlers do not target players. The companion owner setting is separate from the CC:Tweaked Queen's player record.

## Growth safety

Growth uses random ticks in already-loaded chunks. It does not force-load chunks. New growth and nest spawning pause when any online player is within 24 blocks of the source or destination. Infection never replaces block entities, fluids, ores, chests, machines or unknown blocks.

Blight targets the curated Spore ID allowlist only. Verify those IDs against the exact installed Spore build.

## Operator commands

    /hive growth status
    /hive growth pause
    /hive growth resume
    /hive owner set <player>
    /hive owner clear
    /hive spawn crawler
    /hive infection list

Use one Control Port per world in this release. The world pause and protected owner are persisted.

## Build

Requires Java 21 and Gradle 8.10.2. From this directory:

    gradle --no-daemon clean build

The JAR is generated in build/libs/. The repository's GitHub Actions workflow publishes a downloadable artifact on successful builds and can attach the JAR to a GitHub Release when a tag named hive-vX.Y.Z is pushed.
