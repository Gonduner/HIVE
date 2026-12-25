# HIVE Infection mod – installation

The NeoForge companion mod adds native HIVE blocks, surface tendrils, nests and a first autonomous creature. It is separate from the CC:Tweaked Lua programs.

## What it adds

- hive:hive_biomass: slow spread into selected natural terrain and Spore biomass.
- hive:hive_core: faster growth anchor. It can bud a nest above itself and grow tendrils.
- hive:hive_blight: specialised strain that converts only curated Spore biomass IDs.
- hive:hive_cable: thin surface-attached tendrils that grow into adjacent air while staying connected to solid terrain.
- hive:hive_nest: slowly produces up to three nearby HIVE Crawlers.
- hive:hive_carapace: tough dark block used as an industrial building material.
- hive:hive_control_port: redstone-powered emergency stop.
- hive:hive_crawler: fast native biomechanical hunter with a custom model and melee AI.
- hive:hive_brute: rare, larger brood guardian with more health, armour and attack damage.
- hive:hive_ichor: resource dropped by dead HIVE organisms and used in crafting.

## Build and download

The JAR is a **build artifact**, so it is not shown as a normal source file in the repository tree. GitHub Actions compiles it from companion-mod/.

1. Open the HIVE Actions page: https://github.com/Gonduner/HIVE/actions
2. Open the newest successful HIVE companion mod build.
3. Download the artifact named HIVE-Infection-NeoForge-1.21.1.
4. Extract the ZIP; it contains the mod JAR.

Artifacts are retained for 90 days. A tagged release named hive-vX.Y.Z also triggers a GitHub Release that attaches the JAR.

The mod targets Minecraft 1.21.1, Java 21 and NeoForge 21.1.268 or newer. It is not a plain Forge JAR. Check your modpack's exact loader version.

## Install on server and clients

1. Stop the Minecraft server.
2. Put the JAR in the server's mods folder.
3. Put the same JAR in the mods folder of every client that joins.
4. Start the server and clients with matching mod files.

The mod is not installed on CC:Tweaked computers or turtles.

## Register the protected owner

The companion mod stores its own protected player UUID in the world save. Before allowing crawlers to spawn or testing hostile behaviour, run this as an operator:

    /hive owner set <your-online-player-name>

For example:

    /hive owner set @p

Verify the command confirms your name and UUID. Until an owner is registered, native HIVE Crawlers refuse to target all players. After registration, the crawler AI can target non-owner players.

The CC:Tweaked Queen has a separate owner record. You must also register the same player on the Queen computer:

    owner YOUR_MINECRAFT_USERNAME
    players

The two owner records are not automatically synchronized.

## Seed the first infection

Use creative mode or server commands to place starting blocks. Survival players can craft their first Biomass from sculk, rotten flesh and black dye:

    /give @p hive:hive_biomass 64
    /give @p hive:hive_core 16
    /give @p hive:hive_blight 32
    /give @p hive:hive_nest 2
    /give @p hive:hive_carapace 64

Place Biomass on eligible terrain or Spore biomass. Place a Core as an expansion anchor. Cores occasionally bud a Nest above themselves. Nests slowly produce Crawlers and occasionally the heavier Brute, capped at three organisms within their local 20-block population area. Nests can also grow small carapace ribs and cable tendrils.

Use Blight near Spore biomass for a specialised anti-Spore front. Cable tendrils grow into nearby air only when they remain adjacent to solid terrain. HIVE organisms drop Ichor, used to craft Cores, Blight and Nests.

## Growth and compatibility rules

Growth uses Minecraft random ticks. It runs only in loaded chunks and never force-loads chunks. Spread is paused if any online player is within 24 blocks of the source or target block.

The curated allowlist includes selected vanilla terrain and hard-coded Spore registry IDs. It never replaces block entities, fluids, ores, chests, machines or unknown blocks. Spore block IDs can differ between mod releases. Run `/hive spore audit` in-game: it reports how many configured IDs are registered and lists several missing IDs. It audits block IDs only; it does not prove that every Spore creature is targetable by HIVE AI.

The four main natural growth profiles use defaults that can be changed in the generated server config at `<world>/serverconfig/hive-server.toml`. Lower chance denominators make growth more frequent; the values are random-tick probabilities, not seconds.

The four main natural growth profiles are:

| Strain | Spread roll | Max conversions per successful roll | Targets |
|---|---:|---:|---|
| Biomass | 1 in 8 | 1 | Selected terrain + Spore |
| Core | 1 in 3 | 2 | Selected terrain + Spore |
| Blight | 1 in 4 | 2 | Spore allowlist only |
| Cable | 1 in 7 | 1 air cell | Air adjacent to a solid surface |

These are probabilities per random block tick, not real-time intervals. The actual spread speed depends on chunk activity and the world's random tick speed. Core-created Cables use an additional chance roll.

The hostile aura affects hostile Monster entities only. It never targets player entities, and HIVE Crawlers are excluded from HIVE aura damage.

## Emergency shutdown

Place one HIVE Emergency Control Port directly below the Queen computer, where the Queen's default redstone bottom output can power it. Alternatively, connect the configured redstone side to the port.

- Powered = natural growth and nest spawning paused.
- Unpowered = natural growth and nest spawning allowed.

On the Queen:

    shutdown
    resume

The Queen saves its emergency latch and restores the redstone output when it reboots. The Java mod persists its growth pause in the world save.

Operator fallback commands:

    /hive growth status
    /hive growth pause
    /hive growth resume

Use one Control Port in this release; multiple ports are not coordinated. The growth pause also disables Nest spawning and freezes existing Crawlers/Brutes. A redstone pause and a manual operator pause are saved independently, so an unpowered port cannot cancel `/hive growth pause`.

## Useful mod commands

    /hive owner set <player>
    /hive owner clear
    /hive spawn crawler
    /hive spawn brute
    /hive infection list
    /hive spore audit
    /hive growth status

## Safe first test

Use a backup or disposable creative world:

- Verify all HIVE block items appear in the creative tab.
- Place Biomass next to dirt and a verified Spore biomass block; observe random-tick growth.
- Compare a Core and Blight in separate test patches.
- Confirm Cable grows along solid surfaces and does not float through open air.
- Confirm Nest production stays locally capped.
- Register the owner and verify Crawlers ignore that player.
- Have a second test player join and verify only that player is a valid player target.
- Confirm player buffers pause new block growth close to any online player.
- Place a chest, machine, ore, block entity and unknown mod block next to infection; verify none are converted.
- Pause growth using the Control Port and operator command; verify spreading and Nest spawning stop.
- Restart the server and verify the saved pause/owner settings remain.

Do not use a valuable survival world until this test and the CC:Tweaked test plan have passed.
