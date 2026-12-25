# HIVE Standalone – Installation

This branch builds the standalone NeoForge HIVE infection. It is not the legacy turtle installation.

## Download

Open the [standalone HIVE build](https://github.com/Gonduner/HIVE/actions/runs/51830229487), then download the artifact named HIVE-Standalone-NeoForge-1.21.1 from the Artifacts section. Extract the ZIP to obtain the JAR.

Artifacts are retained for 90 days. The full source lives in standalone-mod/.

## Requirements

- Minecraft 1.21.1
- Java 21
- NeoForge 21.1.268 or a compatible 21.1.x loader (verify your exact modpack version).

The standalone JAR uses mod id hive. Do not install it alongside the older HIVE companion JAR because both contain the same mod id and registry IDs.

## Install

1. Back up your world.
2. Stop the server.
3. Put the standalone JAR in the server's mods folder.
4. Put the same JAR in every player's client mods folder.
5. Start server and clients with matching mod files.

No CC:Tweaked, turtles, wireless modems, Advanced Peripherals, GPS hosts or Lua installer is required.

## Natural world infection

Natural seeding is enabled by default. Every 2400 server ticks (about two minutes), HIVE tries to place one new seed per dimension in already-loaded chunks around active players, 32–64 blocks away. Most seeds are Biomass; around one in twelve is a Core. The seed can spread into configured terrain and Spore biomass through random ticks.

Seeding does not force-load chunks, and new infection is paused within 24 blocks of any online player. If a dimension has no active players, no new natural seeds are created there. Existing infection spreads only while its chunks are loaded and receiving random ticks.

## Protect the owner

Before enabling multiplayer hostility, run:

    /hive owner set YOUR_USERNAME

Until an owner is registered, HIVE creatures do not target any player. After registration they may target other players, but must exclude the registered owner. To disable player hostility, run:

    /hive owner clear

## Commands

    /hive infection status
    /hive territory status
    /hive territory list
    /hive growth status
    /hive growth pause
    /hive growth resume
    /hive owner set <player>
    /hive owner clear
    /hive spawn crawler
    /hive spawn brute
    /hive spore audit

## Server tuning

After the first launch, edit <world>/serverconfig/hive-server.toml. The options control automatic seeding, timing, distance from players, seed counts, Biomass/Core/Blight/Cable spread rates, Nest production, Brute rarity, safety radius and saved territory limits.

A manual pause and the optional redstone Control Port stop are saved. A pause also freezes existing HIVE creatures.

## Important limits

HIVE uses an explicit vanilla and Spore block allowlist. It does not replace block entities, fluids, ores, chests, machines or unknown blocks. Run /hive spore audit to see which configured Spore block IDs exist in your installed modpack. This does not verify every Spore creature.

The current infection is gradual and surface-oriented. It does not yet include full biome world generation, advanced resource harvesting, large industrial base construction, complete chunk territory mapping or an extensive creature roster. Test in a disposable copy of your exact modpack before using a valuable survival world.
