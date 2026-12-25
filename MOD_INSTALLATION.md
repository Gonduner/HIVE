# HIVE Standalone — Installation

**Release candidate:** 1.0.0-rc1  
**Target:** Minecraft 1.21.1 · Java 21 · NeoForge 21.1.268+

This is the standalone infection mod. It does **not** require CC:Tweaked, turtles, a Queen computer, wireless modems or Advanced Peripherals.

## Download

Download the current JAR from:

- [HIVE Standalone JAR in this branch](downloads/HIVE-Standalone-NeoForge-1.21.1.jar)
- [Standalone build workflow](https://github.com/Gonduner/HIVE/actions/workflows/standalone-hive.yml)

Do not install the legacy companion JAR at the same time. Both JARs register mod ID `hive`.

## Install on a dedicated server

1. Stop the server and make a complete world backup.
2. Check that the server runs Minecraft 1.21.1, Java 21 and NeoForge 21.1.268 or a compatible 21.1.x loader.
3. Copy `HIVE-Standalone-NeoForge-1.21.1.jar` into the server `mods/` directory.
4. Copy the exact same JAR into every player's client `mods/` directory.
5. Start the server and confirm that HIVE registers without a startup error.
6. Join once. HIVE creates `<world>/serverconfig/hive-server.toml`.
7. Before players explore, whitelist the owner and all trusted players.

## Default infection behaviour

Natural seeding is enabled by default. Every 2,400 server ticks (about two minutes), HIVE attempts one new seed per dimension at a randomly selected location 32–64 blocks from an online player. It only uses already-loaded chunks and avoids the configured 24-block player buffer. A recognised Spore front favours a Core seed.

Biomass and Cores spread through a curated natural-terrain allowlist. Core grows Nests and Resonance Spires; Nests grow cable/carapace structures and produce the four HIVE organisms. Random-tick activity is dependent on loaded chunks and the world's random tick speed.

## Configure player hostility

HIVE targets players by default. Add trusted players by UUID (the player must be online when the command is run):

```text
/hive whitelist add <online player>
/hive whitelist list
```

Remove a player with `/hive whitelist remove <online player>`. Use `/hive whitelist clear` only when all players should become hostile targets again. The old `/hive owner set` and `/hive owner clear` commands remain as single-owner compatibility shortcuts.

## Protect bases

Craft a **Nullfield Anchor** from four Echo Shards, four Netherite Scraps and one Diamond Block. Place it in the chunk you want at the centre of the protected square. The Anchor protects a 3×3 chunk area (48×48 blocks) in that dimension.

Only its recorded placer or a server operator can break it. Pistons cannot move it. Removing it disables the ward. Placing an Anchor does not remove infection already inside the protected area; it stops further HIVE spread, structure growth, siege replacement and HIVE area damage there. It does not replace a general land-claim mod.

## Useful operator controls

```text
/hive help
/hive infection status
/hive infection stop
/hive infection start
/hive growth status
/hive growth pause
/hive growth resume
/hive whitelist add <online player>
/hive whitelist list
/hive ward status
/hive ward list
/hive territory status
/hive spore audit
/hive spore scan
```

All commands require operator permission level 2.

- `infection stop` stops new seed placement only; existing colonies continue.
- `growth pause` pauses existing spread, seeding, structure construction, siege reclamation and HIVE AI.
- The redstone Control Port is a separate stop input. All placed ports are aggregated: a single unpowered port cannot cancel another powered port's stop.
- `growth resume` does not override an active powered Control Port.

## Configuration and performance

Edit `<world>/serverconfig/hive-server.toml` after the first launch. Begin with the defaults. Increase `worldSeedIntervalTicks` to slow new seeds, reduce `worldSeedsPerCycle`, and increase the spread chance denominators to reduce growth. Keep `playerSafeRadius` at 24 or higher on a multiplayer server. `maxProtectionWards` limits the number of registered anchors.

HIVE never force-loads chunks. It skips block entities, fluids, ores, chests, machines and unknown blocks during automatic conversion. Large numbers of active random-ticking blocks and mobs can still affect TPS; monitor your server and avoid aggressive settings until measured.

## Before opening to players

- [ ] Back up the world.
- [ ] Confirm identical mod JAR on server and clients.
- [ ] Whitelist the owner and staff.
- [ ] Craft/place/test a Nullfield Anchor including the three chunk edges.
- [ ] Verify non-owners cannot break anchors.
- [ ] Test restart persistence for whitelist, wards and powered Control Ports.
- [ ] Test HIVE growth and Spore compatibility in a copied world.
- [ ] Monitor TPS before increasing infection rates.

See [HIVE_TUTORIAL.md](HIVE_TUTORIAL.md) for player survival and commands, [SERVER_DEPLOYMENT.md](SERVER_DEPLOYMENT.md) for administration, and [TEST_PLAN.md](TEST_PLAN.md) for detailed tests.
