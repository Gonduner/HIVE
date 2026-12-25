# HIVE – Techno-Organic Colony

**Current development line:** HIVE 3.x CC:Tweaked swarm + NeoForge infection companion  
**Target:** Minecraft 1.21.1 / NeoForge 21.1.268+ / Java 21 / CC:Tweaked 1.122.0  
**Status:** development release candidate. Build checks pass, but Minecraft gameplay still requires live testing in the target modpack.

HIVE is a hostile, machine-organic infection inspired by industrial biomechanical horror: black matter, red internal light, hard carapace, cable tendrils and a central growth intelligence. The project currently has two cooperating modules:

1. **CC:Tweaked swarm:** a Queen computer coordinates turtle Workers, Builders, Suppliers and Sentinel units.
2. **NeoForge infection companion:** adds naturally spreading HIVE blocks, a crawler organism, nests, player protection and persistent world controls.

The companion is an actual Minecraft mod, not a Lua script. It does not need to be installed on CC computers or turtles.

## Current companion-mod features

| Block / entity | Behaviour |
|---|---|
| hive:hive_biomass | Slow conversion of approved natural terrain and Spore biomass; weak hostile-mob aura; can seed cable tendrils. |
| hive:hive_core | Faster multi-face growth; stronger hostile-mob aura; can bud a brood nest and grow tendrils. |
| hive:hive_blight | Specialist strain that targets the curated Spore biomass allowlist and applies a stronger local corruption field. |
| hive:hive_cable | Thin, non-colliding tendrils that creep through air along solid surfaces. |
| hive:hive_nest | Produces HIVE Crawlers with a local population cap. |
| hive:hive_carapace | Hard, dark construction material for HIVE structures. |
| hive:hive_control_port | Redstone input that pauses/resumes natural HIVE growth and organism spawning. |
| hive:hive_crawler | Native HIVE creature with a custom model, melee AI, hostile-mob targeting and protected-owner exclusion. |

### Crawler safety and hostility

The companion mod has its own persistent owner UUID, stored in the world save. An operator must register it using:

    /hive owner set <player>

Until an owner is registered, native HIVE creatures do not target any players. After registration, they may target other players but must exclude the registered owner. The CC:Tweaked Queen has a separate owner record: also register the owner with owner <username> on the Queen computer. The two records do not automatically synchronize.

Crawlers hunt hostile Monster entities as well as non-owner players. They are produced by nests, which are occasionally budded above mature Cores. Nest production is capped to three nearby Crawlers per nest area. Test this in a backup world before enabling PvP hostility.

### Infection rules

Natural growth runs only in loaded chunks, uses Minecraft random ticks and never force-loads chunks. It pauses when a player is within 24 blocks of the source or destination. It will not replace block entities, fluids, ores, chests, machines or unknown blocks.

The target allowlist includes selected vanilla soil/terrain blocks and a curated list of spore: block IDs. The target IDs are intentionally explicit: a block not in the list is not converted. Verify the list against the exact Spore build installed on your server.

- Biomass: 1-in-8 spread roll, at most one adjacent conversion.
- Core: 1-in-3 spread roll, at most two adjacent conversions.
- Blight: 1-in-4 spread roll, up to two Spore-only conversions.
- Cable: surface-attached air growth; no free-floating or chunk-forced growth.

The probabilities are rolls when a source receives a random tick, not seconds or guaranteed per-block timers. Actual speed depends on loaded chunks and randomTickSpeed.

Hostile-mob auras affect Monster entities only, not players. HIVE Crawlers are excluded from their own infection's aura.

## Current CC:Tweaked roles

| Role | Implemented behaviour |
|---|---|
| QUEEN | Registers drones, stores owner UUID, scans players, assigns roles, changes infection mode, handles RAID and emergency stop. |
| WORKER | Patrols a bounded square spiral, converts approved blocks, clears selected low plants, returns to unload salvage and refuel. |
| BUILDER | Builds a small seven-block relay shelter/node, then stands by. |
| SUPPLIER | Transfers approved fuel items between adjacent chests. It does not transport fuel to remote Workers. |
| SOLDIER | Stationary threat-alert sentinel with optional speaker. It does not physically attack in this Lua release. |

The default patrol sector is 6 × 4 cells. Workers have a 4-sector patrol radius in normal mode and an 8-sector radius in OVERDRIVE. These are navigation bounds, not guaranteed infected-area dimensions.

## Queen commands

    status
    players
    owner <online-player-name>
    owner clear
    mode biomass
    mode world confirm
    mode overdrive confirm
    mode off
    raid arm
    raid disarm
    raid status
    role <computer_id> WORKER
    role <computer_id> BUILDER
    role <computer_id> SUPPLIER
    role <computer_id> SOLDIER
    recover <computer_id>
    shutdown
    resume
    help

shutdown latches the software emergency stop for drones. For the Java infection, put a HIVE Emergency Control Port directly below the Queen computer and connect the Queen's default bottom redstone output. Without the port, use /hive growth pause from the server console as well.

## Companion-mod operator commands

    /hive growth status
    /hive growth pause
    /hive growth resume
    /hive owner set <player>
    /hive owner clear
    /hive spawn crawler
    /hive infection list

The growth pause and owner UUID are saved in the world data. Redstone Control Port power is synchronized with this saved pause state. Use one Control Port per world; multiple independent ports are not intended in this release.

## Installation overview

1. Back up the Minecraft world.
2. Confirm Minecraft 1.21.1, Java 21 and NeoForge 21.1.268 or newer.
3. Build/download the companion JAR from the GitHub Actions artifact or a tagged GitHub Release.
4. Install the same JAR in the server and every client mods folder.
5. Install the Lua Queen and drone packages with installer.lua.
6. Register the protected owner in both systems.
7. Set up Player Detector and GPS for turtle owner-proximity checks.
8. Test BIOMASS mode, natural growth, the emergency port and crawler safety in a disposable world.

See MOD_INSTALLATION.md and SERVER_DEPLOYMENT.md.

## Build and verification

- .github/workflows/lua-check.yml parses all Lua files and runs unit tests for cryptography, shared helpers and RAID transitions.
- .github/workflows/companion-mod.yml builds the NeoForge JAR with Java 21 and Gradle 8.10.2. Workflow artifacts are retained for 90 days. Pushing a tag named hive-v* publishes the JAR to a GitHub Release.
- TEST_PLAN.md contains the required in-game tests.

CI success proves source parsing/unit tests and Java compilation only. It does not prove correct behaviour with every mod, server configuration, Player Detector range, chunk loader or multiplayer setup.

## Still not implemented

This is a meaningful prototype, not yet the complete autonomous machine-organism civilization envisioned for the long-term project. Still missing or partial:

- Several native organism classes and specialised roles beyond the first Crawler.
- Resource harvesting, processing, crafting and a self-sustaining fuel/material economy.
- Large procedural structures, connected industrial bases and advanced construction AI.
- A proper colony-wide world-coordinate / chunk territory map.
- Automated chunk-loading integration. HIVE intentionally does not force-load chunks.
- Automatic discovery/validation of Spore registry IDs and full compatibility with every Spore creature/variant.
- A native mod replacement for the turtle Worker/Builder/Supplier logistics.
- Full in-game multiplayer, long-duration performance and emergency-recovery testing.

Do not deploy this release candidate unattended in a valuable survival world until the test plan passes.
