# HIVE – Autonomous World Infection

**Standalone development branch:** `standalone-hive`  
**Module:** `standalone-mod/`  
**Version:** 0.4.0-rc1  
**Target:** Minecraft 1.21.1 · Java 21 · NeoForge 21.1.268+

This branch is the standalone Minecraft-mod direction for HIVE. It does not require CC:Tweaked, ComputerCraft turtles, Advanced Peripherals or a Queen computer. The NeoForge server runs the autonomous infection, propagation, brood structures and native HIVE creatures.

## Get the standalone JAR

**Direct JAR download:** [HIVE-Standalone-NeoForge-1.21.1.jar](downloads/HIVE-Standalone-NeoForge-1.21.1.jar)

The repository JAR is replaced automatically after each successful build. Do not install the legacy companion JAR alongside this one; both use mod ID `hive`.

## Autonomous infection and Spore warfare

HIVE is designed as a dark techno-organic machine infection: black biomass, heavy carapace plates, thick cable tendrils and red internal energy.

- Autonomous seeds are placed in already-loaded areas around active players, at a configurable 32–64 block offset by default.
- When the seeder detects recognised Spore biomass at a candidate site or nearby, it favours a HIVE Core siege foothold instead of ordinary Biomass.
- Cores adapt their spread: Blight against eligible Spore biomass, Vein against common stone and Biomass across eligible natural ground.
- A Core performs bounded siege scans around itself and can convert eligible Spore biomass into Blight beyond adjacent blocks.
- Cores can grow Brood Nests. Nests produce Crawlers, fast Reapers, Brutes and rare Siege Breakers.
- HIVE organisms prioritise living Spore command-node entities with Hivemind/Proto Mind-like IDs, then other Spore-namespace mobs, then ordinary threats.
- Siege Breakers are heavy armoured units with a periodic shockwave that damages only Spore-namespace mobs.
- HIVE organisms periodically reacquire Proto/Reconstructed Mind-like Spore entities inside their follow range, and nearby Nests increase brood production when Spore forces are detected.
- `/hive spore scan` lists loaded Spore Mob registry IDs and reports how many match HIVE's command-node detector within 96 blocks.
- HIVE gradually replaces the two Proto dome shells with black carapace, establishes an outer Core outpost, and persists the death site for Brain Remnant cleanup and replacement structures.
- HIVE avoids block conversion and new growth inside the configured safety radius around all online players. It never force-loads chunks and skips block entities.

This is a gradual autonomous infection, not an instant world takeover. It now has an initial siege foothold mechanic, but it does not yet understand every Spore structure or guarantee victory over a fully mature colony.

## Setup

1. Use a disposable or copied world for initial testing.
2. Confirm Minecraft 1.21.1, Java 21 and a compatible NeoForge 21.1.x loader.
3. Install the same JAR on the server and all clients.
4. Register the protected player before enabling player hostility:

       /hive owner set YOUR_USERNAME

5. Inspect the infection and audit recognised Spore block IDs:

       /hive infection status
       /hive territory status
       /hive spore audit
    /hive spore scan

Until an owner UUID is registered, HIVE creatures do not target players. After registration, they may target other players but exclude the owner.

## Commands

    /hive growth status
    /hive growth pause
    /hive growth resume
    /hive owner set <player>
    /hive owner clear
    /hive spawn crawler
    /hive spawn reaper
    /hive spawn brute
    /hive spawn siegebreaker
    /hive infection status
    /hive territory status
    /hive territory list
    /hive siege status
    /hive spore audit

All commands require operator permission level 2.

## Server configuration

The colony takeover is paced by colonySiegeIntervalTicks, colonyDomeSamples and colonyDomeConversions. One-for-one dome/remnant replacement uses colonyReplacementPlayerBuffer (8 blocks by default); new HIVE blocks keep the regular playerSafeRadius (24 blocks).


After first launch, edit `<world>/serverconfig/hive-server.toml`. Settings include natural seeding, siege-front detection radius, Core siege radius/sample count/chance, spread rates, player-safe radius, Nest production, organism rarity and territory record limits.

## Development status

The standalone JAR compiles through the branch's GitHub Actions workflow and is published in `downloads/` after successful builds. This release adds siege-front Core seeding, Core-range Blight pressure, Hivemind-like entity target priority and the heavy Siege Breaker.

Still in development: exact Spore 2.2.0j structure/entity compatibility, complete Calamity response, strategic route planning, structure-level weak-point destruction, bespoke Blockbench models and animations, large industrial structures, resource logistics, multiplayer balance and large-colony performance testing. Treat this as an alpha; back up worlds and test the siege system in a disposable copy first.

The older CC:Tweaked system remains on the repository's `main` branch and is not required by this standalone branch.
