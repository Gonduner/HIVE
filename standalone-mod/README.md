# HIVE – Standalone World Infection

HIVE is a standalone NeoForge mod for Minecraft 1.21.1. It is an autonomous techno-organic machine infection: black biomass, armoured plates, cable tendrils and red internal energy. It does not require CC:Tweaked, turtles, Advanced Peripherals or a Queen computer.

## Core behaviour

1. **Autonomous seeding:** every configured interval, the infection director checks eligible terrain in already-loaded areas around active players. It can place Biomass or a stronger Core at a configurable distance.
2. **Siege footholds:** when a seed site is on eligible Spore biomass or near a detected Spore growth block, HIVE plants a Core instead of ordinary Biomass. Siege footholds have their own saved per-chunk record, so a previous normal seed does not permanently block a later outpost.
3. **Adaptive propagation:** Biomass and Core spread through vanilla terrain and recognised Spore biomass. Cores turn eligible Spore targets into Blight, common stone into Vein and other eligible ground into Biomass.
4. **Core siege pressure:** a Core performs a bounded random-sample scan around itself and can convert one eligible Spore biomass block per successful siege pulse. It does not load chunks and skips block entities and the player safety radius.
5. **Colony formation:** Cores can bud Brood Nests. Nests grow dark carapace ribs and cable tendrils and slowly spawn Crawler, Reaper, Brute and rare Siege Breaker organisms.
6. **Rival-infection warfare:** organisms prioritise living Spore-namespace command-node entities whose IDs resemble Hiveminds/Proto Minds, then other Spore mobs, then ordinary threats. Reapers are fast interceptors; Siege Breakers are heavy assault units with a Spore-only shockwave.
7. **Blight countermeasure:** HIVE Blight damages nearby Spore-namespace monsters and converts recognised Spore biomass blocks into HIVE Blight. It does not convert arbitrary blocks or entities.
8. **Native AI and owner policy:** HIVE creatures may target non-owner players only after an operator registers the protected owner UUID. Block growth pauses around every online player.
9. **Persistent territory:** pause state, protected owner, seeded chunks, siege-seeded chunks and infected-growth chunks are saved in the world data.

## Proto Hivemind colony reclamation

HIVE now samples the two documented Proto biomass dome shells, at radii 16 and 32, and converts only the exact dome materials into HIVE Carapace. A Core outpost is attempted just beyond the dome, provided loaded eligible terrain is available and the normal 24-block player buffer is clear.

When a Proto Hivemind or Hivetumor dies, HIVE saves its location. The reclamation director continues after the entity disappears and after a server restart. It replaces Brain Remnants and nearby Reconstructed Mind/Biomass Lump blocks so the documented remnant cluster cannot mature into a new Hivetumor. Reclaimed Brain Remnants can become HIVE Cores; those Cores slowly grow Brood Nests, tendril cables and carapace ribs.

Only the five documented dome block IDs are used for shell conversion: spore:biomass_block, spore:calcified_biomass_block, spore:gastric_biomass_block, spore:sicken_biomass_block and spore:rooted_biomass. Conversion is one-for-one and skips block entities, unloaded chunks and unknown blocks. The close-range replacement buffer is 8 blocks; new HIVE structure placement still uses the normal 24-block player-safe radius.

Siege Breakers also apply Weakness while fighting a Proto Hivemind. Spore's low-health Resistance phase is suppressed while this effect is active.
## Included content

- `hive:hive_biomass` — primary terrain infection.
- `hive:hive_core` — stronger infection anchor and siege outpost.
- `hive:hive_blight` — Spore-focused adaptive strain.
- `hive:hive_vein` — mineral-infiltration strain for common stone, not ores.
- `hive:hive_cable` — surface tendril.
- `hive:hive_nest` — brood production structure.
- `hive:hive_carapace` — hardened construction matter.
- `hive:hive_crawler` — common infection hunter.
- `hive:hive_reaper` — fast anti-Spore interceptor.
- `hive:hive_brute` — heavy guardian.
- `hive:hive_siegebreaker` — heavily armoured assault organism with a Spore-only pulse.
- `hive:hive_control_port` — optional redstone emergency stop.
- `hive:hive_ichor` — organism drop and crafting resource.

## Installation

- Minecraft 1.21.1
- Java 21
- NeoForge 21.1.268 or newer (check your modpack's exact loader version)

Install the JAR in the server and every client mods folder. This standalone JAR uses mod ID `hive`; do not install the older HIVE companion JAR at the same time because both register the same mod ID and content IDs. No Lua installation is required.

## First start

HIVE's natural seeder is enabled by default. It checks around active players every two minutes and tries to establish one new seed per dimension per pass, at 32–64 blocks from players. It avoids a 24-block radius around every online player. Most ordinary seeds are Biomass; occasional seeds are Cores. At recognised Spore fronts, it favours a Core siege foothold.

The world must be actively played for new seeds to appear. HIVE does not force-load chunks, and seeding stops when a dimension has no online players. Once a patch exists, random-tick growth continues only in loaded chunks.

For a new server, test in a disposable world first. For an existing Spore colony, let the area load and allow the seeder to discover its biomass frontier. HIVE's assault is gradual, not an instant dome deletion.

## Owner protection

Register the one protected player before enabling player hostility:

    /hive owner set <your-online-player-name>

Until an owner is registered, HIVE creatures cannot target any player. After registration, they may target other players but must exclude the owner. To disable player hostility again:

    /hive owner clear

The block infection itself has a separate player buffer and does not place or spread within the configured radius of any online player.

## Commands

    /hive infection status
    /hive infection list
    /hive territory status
    /hive territory list
    /hive siege status
    /hive growth status
    /hive growth pause
    /hive growth resume
    /hive owner set <player>
    /hive owner clear
    /hive spawn crawler
    /hive spawn reaper
    /hive spawn brute
    /hive spawn siegebreaker
    /hive spore audit
    /hive spore scan

`/hive spore scan` checks loaded living Spore Mob entities within 96 blocks of the command source, reports whether any are recognised as Proto/Reconstructed Mind command nodes and lists the registered entity IDs found. It does not inspect dormant blocks or unloaded chunks. Commands require operator permission level 2.

## Server configuration

New colony reclamation settings:
- colonySiegeIntervalTicks: 40 ticks between shell conversion pulses.
- colonyDomeSamples: 256 candidate shell positions per pulse.
- colonyDomeConversions: up to 6 documented dome blocks converted per pulse.
- colonyReplacementPlayerBuffer: 8-block minimum distance for one-for-one dome/remnant replacement. New structures still use playerSafeRadius (24 by default).

After first launch, edit:

    <world>/serverconfig/hive-server.toml

| Setting | Default | Meaning |
|---|---:|---|
| naturalWorldSeeding | true | Allow HIVE to seed itself in explored, already-loaded terrain. |
| worldSeedIntervalTicks | 2400 | Time between seeding passes (120 seconds). |
| worldSeedMinRadius / worldSeedMaxRadius | 32 / 64 | Player distance for new seeds. |
| worldSeedsPerCycle | 1 | New seeds per dimension per pass. |
| worldCoreSeedChance | 12 | 1 in 12 ordinary seeds is a Core. |
| siegeSeedRadius | 8 | Radius for recognising a nearby Spore front. |
| coreSiegeRadius | 12 | HIVE Core's Spore assimilation radius. |
| coreSiegeSamples | 24 | Bounded samples per Core siege pulse. |
| coreSiegeChance | 3 | One siege pulse per three Core random ticks. |
| playerSafeRadius | 24 | No new spread/seed near any online player. |
| reaperChance | 5 | One Reaper per five successful Nest spawn rolls. |
| siegebreakerChance | 12 | One Siege Breaker per twelve successful Nest spawn rolls. |

Smaller spread/siege chance denominators mean faster activity. Actual rate depends on random tick speed and loaded chunks. Increasing sample counts, siege radius or the number of simultaneous Cores can affect server performance; use moderate settings.

## Reactive assault behaviour

HIVE organisms periodically search within their follow range for Proto/Reconstructed Mind-like entities and switch to those command nodes over ordinary targets. Brood Nests inspect a 48-block threat area; nearby Spore forces make them spawn brood more frequently, and a nearby command node increases the relative chance of spawning a Siege Breaker. Reapers and Siege Breakers have wider deployment restrictions so they can leave the immediate Nest area to attack.

## Spore compatibility and limitations

HIVE recognises Spore entities by the `spore` registry namespace. Names resembling Hiveminds/Proto Minds receive highest target priority, but this depends on the target being a living Mob registered under that namespace. If the installed Spore build uses another ID or a non-Mob controller, HIVE cannot automatically attack it yet.

Block assimilation uses a curated allowlist plus conservative Spore biomass-name matching. Hivemind/Proto Mind and Calamity-named blocks are excluded from automatic block conversion; the living organisms are combat targets. All block conversion skips block entities, fluids, unloaded chunks and positions within the player safety radius. `/hive spore audit` checks configured explicit block IDs; it does not prove that every Spore structure or entity is compatible.

This is an alpha development build. The new siege mechanics compile in CI, but must still be tested in your exact Spore 2.2.0j world. No live multiplayer, large-colony balance or performance test has been performed. The Siege Breaker currently shares the prototype crawler model with a larger scale and generated texture; bespoke Blockbench models/animations, actual structure-level Phroto Mind destruction, resource logistics and strategic pathfinding remain future work.

## Build from source

From the repository root:

    gradle --no-daemon -p standalone-mod clean build

The output JAR is created under `standalone-mod/build/libs/`. GitHub Actions also builds the branch and publishes the compiled JAR under `downloads/`.
