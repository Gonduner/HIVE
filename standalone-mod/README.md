# HIVE – Standalone World Infection

HIVE is a standalone NeoForge mod for Minecraft 1.21.1. It is an autonomous techno-organic infection and does not require CC:Tweaked, ComputerCraft turtles, Advanced Peripherals or a Queen computer.

## Core behaviour

1. **Autonomous seeding:** every configured interval, the infection director checks eligible terrain in already-loaded areas around active players. It can place Biomass or, more rarely, a stronger Core at a configurable distance. Each chunk is checked only once.
2. **Adaptive propagation:** Biomass and Core spread through a strict vanilla terrain and Spore block allowlist using random ticks. When a Core consumes a configured Spore block, it produces HIVE Blight instead of ordinary Biomass. Blight then specialises in consuming further Spore blocks. Cable tendrils creep along solid surfaces.
3. **Colony formation:** Cores can bud Brood Nests. Nests grow limited carapace ribs and cables and slowly spawn Crawler organisms, with a rare Brute.
4. **Rival-infection warfare:** HIVE organisms detect monsters registered under the `spore` entity namespace and prioritise them over ordinary hostile mobs. Brood Nests can produce fast Reapers specialised for hunting Spore organisms.
5. **Blight countermeasure:** HIVE Blight damages nearby Spore-namespace monsters and converts configured Spore biomass blocks into HIVE Blight. It does not convert arbitrary blocks or entities.
6. **Native AI and owner policy:** Crawlers, Reapers and Brutes defend the infection against hostile monsters. They can target non-owner players only after an operator registers the protected owner UUID.
7. **Persistent territory:** pause state, protected owner, seeded chunks and chunks where new HIVE blocks were placed are saved in the world data.
5. **Persistent territory:** pause state, protected owner, seeded chunks and chunks where new HIVE blocks were placed are saved in the world data.

## Included content

- hive:hive_biomass — primary terrain infection.
- hive:hive_core — stronger infection anchor and adaptive strain source.
- hive:hive_blight — Spore-focused adaptive strain.
- hive:hive_vein — mineral-infiltration strain that converts common stone, not ores.
- hive:hive_cable — surface tendril.
- hive:hive_nest — brood production structure.
- hive:hive_carapace — hardened construction matter.
- hive:hive_control_port — optional redstone emergency stop.
- hive:hive_crawler — fast brood hunter.
- hive:hive_brute — rare heavy guardian.
- hive:hive_reaper — fast anti-Spore hunter produced by Brood Nests.
- hive:hive_ichor — organism drop and crafting resource.

## Installation

- Minecraft 1.21.1
- Java 21
- NeoForge 21.1.268 or newer (check the target modpack's exact loader version)

Install the JAR in the server and every client mods folder. This standalone JAR uses mod id hive; do not install the older HIVE companion JAR at the same time because both register the same mod id and content IDs.

No Lua installation is required.

## First start

HIVE's natural seeder is enabled by default. It checks around active players every two minutes and tries to establish one new seed per dimension per pass, at 32–64 blocks from players. A seed is placed only on selected natural terrain in an already-loaded chunk, at least 24 blocks from every online player. Most seeds are Biomass; occasional seeds are Cores.

The world must be actively played for new seeds to appear. HIVE does not force-load chunks, and seeding stops when a dimension has no online players. Once a patch exists, normal random-tick spread can continue in loaded chunks even when the seeder is idle.

For a new server, let the world run for a while with the default settings. Use a disposable world first to check the appearance and pace.

## Owner protection

One protected owner UUID is stored in the save. Before enabling player hostility, register the protected player:

    /hive owner set <your-online-player-name>

Until an owner is registered, HIVE creatures cannot target any player. After registration, they may target other players but must exclude the registered owner. To disable player hostility again, use:

    /hive owner clear

The block infection itself has a separate player buffer and does not place or spread within the configured radius of any online player.

## Commands

    /hive infection status
    /hive infection list
    /hive territory status
    /hive territory list
    /hive growth status
    /hive growth pause
    /hive growth resume
    /hive owner set <player>
    /hive owner clear
    /hive spawn crawler
    /hive spawn brute
    /hive spawn reaper
    /hive spore audit

Commands require operator permission level 2.

## Server configuration

After first launch, edit:

    <world>/serverconfig/hive-server.toml

Important defaults:

| Setting | Default | Meaning |
|---|---:|---|
| naturalWorldSeeding | true | Let HIVE seed itself in explored terrain. |
| worldSeedIntervalTicks | 2400 | Time between seeding passes (120 seconds). |
| worldSeedMinRadius | 32 | Minimum player distance for a new seed. |
| worldSeedMaxRadius | 64 | Maximum player distance for a new seed. |
| worldSeedsPerCycle | 1 | New seeds per dimension per pass. |
| worldCoreSeedChance | 12 | 1 in 12 seeds is a Core. |
| playerSafeRadius | 24 | No new spread/seed near any online player. |
| biomassSpreadChance | 8 | Biomass one-in-eight random tick roll. |
| coreSpreadChance | 3 | Core one-in-three random tick roll. |
| blightSpreadChance | 4 | Blight one-in-four Spore-only roll. |
| veinSpreadChance | 5 | Vein one-in-five stone-conversion roll. |

Smaller spread chance denominators mean faster infection. Actual spread rate depends on the world's random tick speed and loaded chunks.

## Infection safety rules

- HIVE only places seeds in already-loaded chunks.
- It never force-loads chunks.
- It avoids any column whose surface is not on the strict natural-terrain allowlist.
- It does not overwrite block entities, fluids, ores, chests, machines or unknown blocks.
- Natural growth and nest spawning pause within the configured safe radius of all online players.
- Crawler/Reaper/Brute player targeting is disabled until the owner UUID is registered.
- HIVE combat AI prioritises registered Spore-namespace monsters; this depends on Spore entities using the `spore` registry namespace.
- A saved growth pause freezes existing HIVE creatures and stops seeding, spreading and nest activity.

Spore compatibility uses a curated explicit block-ID allowlist. Run /hive spore audit to see which configured IDs exist in the exact modpack. The audit checks block registration only. Entity targeting uses the entity registry namespace and does not assume Spore's internal Java classes.

## Build from source

From this repository root:

    gradle --no-daemon -p standalone-mod clean build

The output JAR is created under standalone-mod/build/libs/. GitHub Actions also builds the branch and uploads a 90-day artifact.

This is an alpha development build. Test in a disposable world first. Visuals are procedurally generated prototypes; polished bespoke Blockbench models, extensive animations, broad resource automation, large procedural structures and full world-generation biome integration remain future work.
