# HIVE — Standalone World Infection

**Release candidate:** 1.0.0-rc1  
**Branch:** `standalone-hive`  
**Target:** Minecraft 1.21.1 · Java 21 · NeoForge 21.1.268+  
**Module:** `standalone-mod/`

HIVE is a standalone techno-organic machine infection with black biomass, armoured plates, thick cable tendrils, red internal energy and aggressive organisms. It runs inside the NeoForge server and does not require CC:Tweaked, turtles, Advanced Peripherals or a Queen computer.

## Download and installation

[Download HIVE Standalone NeoForge 1.21.1](../downloads/HIVE-Standalone-NeoForge-1.21.1.jar)

Install the identical JAR on the dedicated server and every client. Do not install the legacy companion JAR at the same time; both register mod ID `hive`.

See the root [HIVE Player Tutorial](../HIVE_TUTORIAL.md), [Dedicated Server Deployment](../SERVER_DEPLOYMENT.md) and [Acceptance Test Plan](../TEST_PLAN.md).

## Infection and organisms

- Autonomous seeding into eligible terrain around active players, only in already-loaded chunks.
- Biomass and Core strains, adaptive Blight against eligible Spore biomass, and Vein conversion of common stone (not ores).
- Core siege scans and gradual reclamation of recognised Proto Hivemind dome materials.
- Persisted colony-death sites, Brain Remnant cleanup and outer Core footholds.
- Brood Nests, cable tendrils, carapace ribs, Resonance Spires and defensive Bastions.
- Crawlers, fast anti-Spore Reapers, Brutes and heavy Siege Breakers.
- Hostile player targeting by default with a persistent UUID whitelist.

## Base protection and safety

The **HIVE Nullfield Anchor** protects its chunk and the eight surrounding chunks (a 3×3 chunk area, 48×48 blocks) from HIVE seeding, block spread, structure growth, siege reclamation and HIVE area-damage pulses. It also makes players inside the protected area invalid HIVE targets and suppresses HIVE organisms that cross into the ward.

Recipe: four Echo Shards, four Netherite Scraps and one Diamond Block. The saved placer owns the Anchor; only that player or a server operator can break it. Pistons cannot move it. Removing it removes the ward. It does not delete HIVE blocks already present and does not protect against non-HIVE threats or other players.

## Player and server control

All commands require operator permission level 2. Use `/hive help` in game.

- `/hive whitelist add|remove|list|clear`
- `/hive infection start|stop|status|list`
- `/hive growth pause|resume|status`
- `/hive ward status|list`
- `/hive territory status|list`
- `/hive siege status`
- `/hive spore audit|scan`
- `/hive owner set|clear` (legacy owner shortcut)
- `/hive spawn crawler|reaper|brute|siegebreaker` (testing)

A manual pause and redstone Control Port stop are separate. Multiple powered Control Ports are aggregated. `infection stop` stops new seeds only; `growth pause` pauses existing spread, construction, siege processing and organism AI.

## Server configuration

After first launch, edit `<world>/serverconfig/hive-server.toml`. Settings include natural seeding, seed distance and interval, Core siege radius, spread rates, player-safe radius, Nest brood rates, colony reclamation sampling, territory caps and the maximum number of Nullfield Anchors.

## Release validation

CI compiles the source, validates registered resource completeness and JSON syntax, verifies NeoForge metadata and publishes the JAR. A successful CI build is not a live multiplayer/Spore/TPS certification. Complete [TEST_PLAN.md](../TEST_PLAN.md) before opening a public server.
