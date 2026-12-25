# HIVE — Standalone World Infection

**Branch:** `standalone-hive`  
**Version:** 0.5.0-rc1  
**Target:** Minecraft 1.21.1 · Java 21 · NeoForge 21.1.268+  
**Module:** `standalone-mod/`

HIVE is an autonomous techno-organic machine infection: black biomass, armoured plates, thick cable tendrils, red internal energy and aggressive organisms. It runs inside the NeoForge server and does not require CC:Tweaked, turtles, Advanced Peripherals or a Queen computer.

## Download and installation

[Download the standalone HIVE JAR](../downloads/HIVE-Standalone-NeoForge-1.21.1.jar)

Install the same JAR on the server and every client. Do not install the older companion JAR alongside this one; both register the same mod ID `hive`.

See the root [HIVE Player Tutorial](../HIVE_TUTORIAL.md) for a step-by-step installation, infection and defence guide, crafting details and the complete command reference.

## Infection systems

- Autonomous seeding into eligible terrain around active players, only in already-loaded chunks.
- Biomass and Core strains, adaptive Blight against eligible Spore biomass, and Vein conversion of common stone (not ores).
- Core siege scans and gradual reclamation of recognised Proto Hivemind dome materials.
- Persisted colony-death sites, Brain Remnant cleanup and outer Core footholds.
- Brood Nests, cable tendrils, carapace ribs, Resonance Spires and defensive Bastions.
- Crawlers, fast anti-Spore Reapers, Brutes and heavy Siege Breakers.
- HIVE is hostile to players by default. Admins can persistently whitelist player UUIDs.

## Base protection

The **HIVE Nullfield Anchor** is a costly craftable block. It protects the anchor's chunk and all eight neighbouring chunks (a 3×3 chunk area, 48×48 blocks) from HIVE seed placement, block spread, structure growth, siege reclamation and HIVE area-damage pulses. It also makes players inside the protected area invalid HIVE targets and suppresses HIVE organisms that cross into the ward.

Recipe: 4 Echo Shards, 4 Netherite Scraps and 1 Diamond Block in a 3×3 pattern, with Echo Shards in the corners, Netherite Scrap on the edge-centres and the Diamond Block in the middle.

Anchor ownership and coordinates are saved in world data. Removing the block removes its protection record. It does not delete HIVE blocks already present, and it does not protect against non-HIVE threats or other players.

## Player and server control

All commands require operator permission level 2.

- `/hive whitelist add <online player>`, `remove`, `list`, `clear`
- `/hive infection start|stop|status|list`
- `/hive growth pause|resume|status`
- `/hive ward status|list`
- `/hive territory status|list`
- `/hive siege status`
- `/hive spore audit|scan`
- `/hive owner set|clear` (legacy single-owner shortcut)
- `/hive spawn crawler|reaper|brute|siegebreaker` (testing)

Use `/hive help` for the in-game command overview. `infection stop` stops only new autonomous seed placement; `growth pause` pauses existing spread, construction, siege processing and organism AI.

## Server configuration

After first launch, edit `<world>/serverconfig/hive-server.toml`. Settings include natural seeding, seed distance and interval, Core siege radius, spread rates, player-safe radius, Nest brood rates, colony reclamation sampling, and the maximum number of Nullfield Anchors.

## Development status

This is an alpha development build. GitHub Actions compiles the source, checks mod metadata and publishes the resulting JAR in `downloads/`. A clean CI build does not replace in-game testing. Back up worlds and test the infection in a copied world before using it on a long-running server.

The older CC:Tweaked system remains on the repository's `main` branch and is not required by this standalone branch.
