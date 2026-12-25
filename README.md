# HIVE – Autonomous World Infection

**Standalone development branch:** standalone-hive  
**Module:** standalone-mod/  
**Version:** 0.1.0-rc1  
**Target:** Minecraft 1.21.1 · Java 21 · NeoForge 21.1.268+

This branch is the standalone Minecraft-mod direction for HIVE. It does not require CC:Tweaked, ComputerCraft turtles, Advanced Peripherals or a Queen computer. The NeoForge server runs the infection director, block propagation, brood structures and native HIVE creatures itself.

## Get the standalone JAR

**Direct JAR download:** [HIVE-Standalone-NeoForge-1.21.1.jar](downloads/HIVE-Standalone-NeoForge-1.21.1.jar)

The same JAR is also attached as a build artifact to each successful workflow run. The repository copy is replaced automatically after each successful build. The source module is in standalone-mod/.

**Important:** this branch uses mod id hive. Do not install the earlier HIVE companion JAR at the same time; both register the same mod id and block/entity identifiers.

## How the autonomous infection works

- Every two minutes by default, the server searches for eligible terrain in already-loaded areas around active players.
- It tries to establish one new seed per dimension per pass, at a configurable distance of 32–64 blocks from players.
- Most seeds are HIVE Biomass; approximately one in twelve is a stronger HIVE Core.
- Biomass spreads across eligible natural terrain; Cores adapt their output to the target: Blight against configured Spore blocks, Vein against common stone, and Biomass across other eligible ground.
- Vein converts a curated list of common stone blocks only; ores, containers, machines, fluids and block entities are excluded.
- Cores can grow Brood Nests. Nests expand an eight-sided carapace perimeter, grow cable tendrils and produce Crawlers, anti-Spore Reapers and rare Brutes.
- HIVE organisms prioritise hostile mobs registered in the Spore entity namespace. Reapers are faster colony hunters; Blight damages nearby Spore monsters and spreads through configured Spore biomass.
- The world stores the protected owner UUID, pause state, already-seeded chunks and infected-growth chunk coordinates.

This is a gradual infection prototype, not an instant world takeover. It only acts in loaded chunks; it never force-loads chunks. It does not seed within 24 blocks of any online player by default.

## First setup

Use a copied or disposable world for the first test.

1. Confirm the modpack is Minecraft 1.21.1 with Java 21 and a compatible NeoForge 21.1.x loader.
2. Install the same JAR on the server and all clients.
3. Start the server and let the world run. Natural seeding is enabled by default.
4. Register the one protected player before allowing any creature to target players:

       /hive owner set YOUR_USERNAME

5. Inspect current infection:

       /hive infection status
       /hive territory status

6. Check Spore block compatibility:

       /hive spore audit

## Emergency pause and useful commands

    /hive growth status
    /hive growth pause
    /hive growth resume
    /hive owner set <player>
    /hive owner clear
    /hive spawn crawler
    /hive spawn brute
    /hive spawn reaper
    /hive infection status
    /hive territory status
    /hive territory list
    /hive spore audit

All commands require operator permission level 2. Until an owner UUID is registered, HIVE creatures do not target players. After registration, they may target other players but exclude the protected owner.

## Tuning

After the first server start, edit:

    <world>/serverconfig/hive-server.toml

The config controls automatic seeding, seeding interval and distance, number of seeds per pass, chance of a Core seed, player safety radius, spread rates, Nest production, Reaper/Brute rarity and territory tracking limits.

See [STANDALONE_HIVE.md](STANDALONE_HIVE.md) and [standalone-mod/README.md](standalone-mod/README.md) for the full explanation and test checklist.

## Development status

The standalone JAR compiles successfully through the branch's GitHub Actions workflow and is stored in downloads/. The packaged JAR includes its NeoForge mod metadata. The code includes adaptive Biomass, Blight and Vein infection strains, native Crawlers, anti-Spore Reapers and Brutes, Spore-priority targeting, Blight countermeasures, expanding Nest structures, Ichor crafting, persistent territory tracking, configurable autonomous seeding and an emergency pause.

Still future work: polished Blockbench models and animations, more creature types, mining/resource processing, large procedural industrial structures, broader Spore entity integration, and full in-game multiplayer/performance testing. The current natural seeder and random-tick growth need testing in your exact modpack before an unattended survival deployment.

The old hybrid CC:Tweaked system is still present in the repository's main branch and in the legacy companion-mod/ folder for comparison; it is not required by standalone-mod/.
