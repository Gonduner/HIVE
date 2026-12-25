# HIVE standalone branch

Branch: `standalone-hive`  
Module: `standalone-mod/`  
Version: `0.5.0-rc1`  
Target: Minecraft 1.21.1, Java 21, NeoForge 21.1.268+  
Mod ID: `hive`

This module is a standalone world infection. It does not load or call CC:Tweaked, the Queen, turtles, Advanced Peripherals or the Lua pairing protocol.

## Player tutorial

See **[HIVE_TUTORIAL.md](HIVE_TUTORIAL.md)** for complete installation steps, how to start and stop the infection, player whitelist instructions, Nullfield Anchor crafting/coverage, survival tactics, server config and every command.

## Infection and structures

The server periodically searches selected terrain around active players, only in already-loaded chunks. Ordinary terrain receives Biomass or occasional Cores. At a recognised Spore biomass front, HIVE instead tries to place a Core siege foothold.

Cores spread Blight into eligible Spore biomass, Vein into common stone and Biomass across eligible natural ground. They can grow Brood Nests and Resonance Spires. Nests grow cable tendrils and carapace ribs, can establish defensive Bastions, and produce Crawlers, Reapers, Brutes and rare Siege Breakers.

Bastions damage hostile monsters and Spore mobs in a limited radius. They do not target players. Siege Breakers have a periodic Spore-only shockwave and can apply Weakness to recognised Proto Hiveminds.

## Player hostility and base protection

HIVE now treats every player as a valid target by default. Use:

```text
/hive whitelist add <online player>
/hive whitelist remove <online player>
/hive whitelist list
/hive whitelist clear
```

Whitelist entries are saved by UUID, so a username change does not lose protection. The older `/hive owner set <player>` and `/hive owner clear` commands remain as compatibility shortcuts.

The **Nullfield Anchor** is a craftable block that protects the chunk in which it is placed and the eight chunks around it: a 3×3 chunk square (48×48 blocks). While active, HIVE cannot seed or spread blocks, grow structures, reclaim Spore dome blocks or deal its area damage inside those chunks. Players standing there are not valid HIVE targets, and HIVE organisms entering the zone are suppressed and removed.

The anchor recipe uses four Echo Shards, four Netherite Scraps and one Diamond Block. Its position, owner and dimension persist in world data. Removing the block removes its protection record. The anchor does not erase HIVE blocks that were already present and is not a universal protection system against other mods or players.

## Spore colony reclamation

While a living Proto is detected, HIVE samples its two documented dome shells (radii 16 and 32) and replaces the five recognised biomass wall blocks with HIVE Carapace. It also attempts an outer Core outpost. On Proto/Hivetumor death, HIVE records a persistent reclamation site and revisits it to reclaim Brain Remnants and nearby regrowth structures.

Only recognised block IDs are converted. The process is gradual, skips block entities and unloaded chunks, and respects Nullfield zones and configured player buffers. HIVE does not force-load chunks.

## Commands

All commands require operator permission level 2. Run `/hive help` for the command groups. The full command-by-command reference is in `HIVE_TUTORIAL.md`.

## Build and download

- **Direct JAR:** [downloads/HIVE-Standalone-NeoForge-1.21.1.jar](downloads/HIVE-Standalone-NeoForge-1.21.1.jar)
- **Workflow:** https://github.com/Gonduner/HIVE/actions/workflows/standalone-hive.yml
- **Build locally:** `gradle --no-daemon -p standalone-mod clean build`

The workflow compiles the project, verifies NeoForge metadata and then publishes the new JAR in `downloads/`.

## Alpha limitations

A successful CI build confirms source compilation and packaging, not full in-game compatibility or balance. Spore entity/structure detection depends on registry identifiers and supported entity types. HIVE does not guarantee victory over every mature colony or every Calamity. Back up worlds and test first in a copy.

The standalone and previous companion JAR both use mod ID `hive`. Install one or the other, never both.
