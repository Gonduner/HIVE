# HIVE Infection companion mod

NeoForge 1.21.1 companion module for the HIVE colony. The Java mod is independent of CC:Tweaked at runtime, although the Queen can operate the emergency port through redstone.

## Current registered content

- hive:hive_biomass — slow terrain/Spore creep and a weak hostile-mob aura.
- hive:hive_core — stronger growth anchor; can bud a brood nest and seed cable tendrils.
- hive:hive_blight — specialist anti-Spore strain.
- hive:hive_cable — surface-attached, non-colliding tendril growth.
- hive:hive_nest — slowly produces Crawlers and rare Brutes, grows limited carapace ribs and cables.
- hive:hive_carapace — heavy dark construction block.
- hive:hive_control_port — redstone emergency pause.
- hive:hive_crawler — fast native creature with melee AI and protected-owner exclusion.
- hive:hive_brute — rare, larger guardian with higher health, armour and damage.
- hive:hive_ichor — crafting resource dropped by HIVE organisms.

The protected owner UUID, growth-pause state and bounded list of HIVE-active chunk coordinates are stored in the Minecraft world save. Set the owner before allowing player hostility:

    /hive owner set @p

Until an owner is registered, HIVE creatures do not target players. The companion owner setting is separate from the CC:Tweaked Queen's player record.

## Growth safety

Growth uses random ticks in already-loaded chunks. It does not force-load chunks. New growth and nest spawning pause when any online player is within 24 blocks of the source or destination. Infection never replaces block entities, fluids, ores, chests, machines or unknown blocks.

Blight targets the curated Spore ID allowlist only. Run `/hive spore audit` to compare configured IDs with the loaded registry. It checks block IDs only, not Spore entity classification.

The chunk territory record stores chunk coordinates where natural growth placed new HIVE material. It is not a full world scan and is not a chunk loader. The record is capped by the server config (default 10,000 entries).

The server config is generated at `<world>/serverconfig/hive-server.toml`. It controls player-safe radius, infection chance denominators, Nest/Brute rates, brood population cap and territory-record cap. Lower chance denominators mean faster infection. Manual pause and Queen redstone pause are independent saved latches.

## Operator commands

    /hive growth status
    /hive growth pause
    /hive growth resume
    /hive owner set <player>
    /hive owner clear
    /hive spawn crawler
    /hive spawn brute
    /hive territory status
    /hive territory list
    /hive infection list
    /hive spore audit

A growth pause freezes existing Crawlers/Brutes as well as stopping spread and Nest production. Use one Control Port per world in this release. The world pause and protected owner are persisted.

## Build

Requires Java 21 and Gradle 8.10.2. From this directory:

    gradle --no-daemon clean build

The JAR is generated in build/libs/. The repository's GitHub Actions workflow publishes a downloadable artifact on successful builds and can attach the JAR to a GitHub Release when a tag named hive-vX.Y.Z is pushed.
