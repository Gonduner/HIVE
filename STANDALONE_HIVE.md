# Standalone HIVE branch

This branch builds a new, independent Minecraft mod from the existing HIVE companion source.

Branch: standalone-hive  
Module: standalone-mod/  
Target: Minecraft 1.21.1, Java 21, NeoForge 21.1.268  
Mod id: hive  
Version: 0.1.0-rc1

This module is a standalone world infection. It does not load or call CC:Tweaked, the Queen, turtles, Advanced Peripherals or the Lua pairing protocol. It runs from the NeoForge server itself.

## How it infects the world

The autonomous world infection director periodically checks selected terrain around active players, at a configurable offset. It only checks already-loaded chunks and only places HIVE on eligible natural surface blocks. Each chunk is checked once and that history is saved.

A new seed is usually Biomass; approximately one in twelve seed placements is a stronger Core by default. Those blocks then use random-tick spread. Cores can create Brood Nests, which grow tendrils/carapace and produce native Crawlers and rare Brutes.

This gives HIVE an independent life cycle:

world seeding -> biomass/core patch -> spread -> nest -> crawler/brute brood -> more territory defence

It is deliberately not a force-loaded instant world takeover. Infection progresses in active chunks and pauses close to players.

## Build and download

- **Direct JAR:** [downloads/HIVE-Standalone-NeoForge-1.21.1.jar](downloads/HIVE-Standalone-NeoForge-1.21.1.jar)
- Workflow: https://github.com/Gonduner/HIVE/actions/workflows/standalone-hive.yml
- Each successful build also uploads a temporary Actions artifact.
- Build locally: gradle --no-daemon -p standalone-mod clean build.

The workflow copies the freshly built JAR into downloads/ on this branch after compilation succeeds, so the repository download always corresponds to the latest successful branch build.

The standalone and previous companion JAR both use mod id hive. Install one or the other, never both.

See standalone-mod/README.md for server configuration, player protection and commands.
