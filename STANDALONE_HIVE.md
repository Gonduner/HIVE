# HIVE Standalone — Server Release Candidate

**Branch:** `standalone-hive`  
**Release:** `1.0.0-rc1`  
**Module:** `standalone-mod/`  
**Target:** Minecraft 1.21.1 · Java 21 · NeoForge 21.1.268+  
**Mod ID:** `hive`

This branch is the standalone HIVE infection. It does not require CC:Tweaked, the Queen, turtles, Advanced Peripherals or the Lua pairing protocol. The older CC:Tweaked project remains on `main`.

## Download and setup

- **JAR:** [HIVE Standalone NeoForge 1.21.1](downloads/HIVE-Standalone-NeoForge-1.21.1.jar)
- **Player tutorial:** [HIVE_TUTORIAL.md](HIVE_TUTORIAL.md)
- **Dedicated server deployment:** [SERVER_DEPLOYMENT.md](SERVER_DEPLOYMENT.md)
- **Acceptance test matrix:** [TEST_PLAN.md](TEST_PLAN.md)

Install the same JAR on the dedicated server and every client. Never install the older companion JAR simultaneously: both use mod ID `hive`.

## Final core feature set

HIVE now contains four infection strains: Biomass for organic terrain conversion, Core as the main growth anchor, Blight for anti-Spore pressure and Vein for common-stone infiltration. Core grows Brood Nests and Resonance Spires. Nests grow tendril cables and carapace ribs, can establish defensive Bastions and deploy Crawlers, Reapers, Brutes and Siege Breakers.

The world seeder attempts one new seed per dimension every 2,400 ticks by default, at 32–64 blocks from online players, only in loaded chunks. The growth system has bounded sampling, a player-safe radius, configurable per-Nest and per-colony organism caps, and curated conversion allowlists. It does not force-load chunks or convert ores, block entities, fluids, chests or machines.

## Player hostility and base protection

Players are hostile targets by default. Server operators can persistently whitelist players by UUID:

```text
/hive whitelist add <online player>
/hive whitelist remove <online player>
/hive whitelist list
/hive whitelist clear
```

The Nullfield Anchor protects a 3×3 chunk square (48×48 blocks) in the dimension where it is placed. It blocks HIVE seed placement, spread, structure growth, siege reclamation, HIVE area damage and HIVE organism entry/targeting. It does not erase existing infection or protect against unrelated threats.

The Anchor is costly: four Echo Shards, four Netherite Scraps and one Diamond Block. Its owner or an operator can remove it; other players cannot break it and pistons cannot move it. Ward ownership and coverage persist across restarts.

## Emergency and server controls

- `/hive infection stop` stops new autonomous seed placement only.
- `/hive growth pause` pauses current growth, construction, siege work and HIVE AI.
- `/hive growth resume` clears the manual pause but cannot override a powered redstone Control Port.
- Multiple Control Ports are aggregated. HIVE remains paused while any registered port is powered.

Whitelist, ward, redstone stop, infection pause, colony records and territory records are stored in world SavedData.

## Spore colony reclamation

HIVE samples recognised Proto Hivemind dome shells and gradually replaces configured biomass wall blocks with Carapace. It can establish outer Core outposts. When a recognised Proto/Hivetumor dies, HIVE saves the site and continues reclamation of Brain Remnants and relevant regrowth blocks after restarts.

The system relies on Spore registry IDs and supported living Mob entities. It does not guarantee compatibility with every Spore addon, boss or Calamity type.

## Release validation

GitHub Actions now:
1. Compiles Java with Java 21 / Gradle 8.10.2.
2. Validates every registered block, item and entity has the required models, translations, recipes and loot tables.
3. Parses every JSON resource.
4. Verifies NeoForge metadata inside the packaged JAR.
5. Publishes the JAR into `downloads/` and uploads a 90-day workflow artifact.

This validates code compilation and repository content. It does **not** replace the live dedicated-server acceptance matrix in [TEST_PLAN.md](TEST_PLAN.md). Treat `1.0.0-rc1` as feature-complete but not production-certified until that matrix has been run in the target modpack.

## Known test-dependent areas

- Actual attack balance and mob population under sustained multi-player load.
- Spore 2.2.0j entity/structure compatibility in a live world.
- Interactions with other mods that alter block breaking, explosions, entity AI or chunk behaviour.
- Server TPS under the intended number of active colonies and players.

Always back up the world before installing or upgrading.
