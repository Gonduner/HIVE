# HIVE 1.0.0-rc1 — Dedicated Server Deployment

This guide is for the **standalone NeoForge mod** on the `standalone-hive` branch. It replaces the old turtle/Queen deployment notes for this branch. The separate CC:Tweaked project remains on `main`.

## 1. Compatibility and files

- Minecraft 1.21.1.
- Java 21.
- NeoForge 21.1.268 or compatible NeoForge 21.1.x.
- HIVE Standalone JAR installed on the dedicated server and every client.
- Do not install the legacy HIVE companion JAR simultaneously; both share mod ID `hive`.

Download the JAR from `downloads/HIVE-Standalone-NeoForge-1.21.1.jar` in this branch. Do not use an older Actions artifact when the direct branch JAR is available.

## 2. First boot

1. Stop the server.
2. Back up the entire world, `server.properties`, `config/` and `defaultconfigs/`.
3. Install the JAR in the server's `mods/` directory.
4. Install the same JAR in each client instance.
5. Start the server and inspect the startup log for HIVE registration and missing resource warnings.
6. Join once; the server config is generated at `<world>/serverconfig/hive-server.toml`.
7. Stop the server before editing config values, then restart to load them.

HIVE is server-authoritative. The infection, whitelist, wards, AI, redstone stops and persistent world state run on the server.

## 3. Mandatory player safety setup

HIVE is hostile to all players by default. Before public access:

1. Join as the owner/operator.
2. Add yourself and every trusted player:
   ```text
   /hive whitelist add <online player>
   ```
3. Verify the list:
   ```text
   /hive whitelist list
   ```
4. Only then open the server to other players.

Entries are persisted by UUID. The command uses an online-player selector, so players must be online when added or removed. The legacy `/hive owner set` / `clear` remains available, but new servers should use the whitelist.

## 4. Base protection with Nullfield Anchors

The Anchor protects a 3×3 chunk square centred on the chunk containing the block (48×48 blocks). It protects only the dimension where it is placed.

Recipe: four Echo Shards in the corners, four Netherite Scraps on the edge-centres and one Diamond Block in the middle.

Only the placer recorded as owner or a server operator can break the Anchor. Pistons cannot move it. The ownership and coverage persist through restart. If the Anchor is removed, its ward is removed.

Ward coverage blocks HIVE natural seeding, block conversion, structure growth, Spore colony replacement, HIVE area damage and HIVE organism targeting/entry. It does not remove pre-existing blocks and is not a general claim against players, Spore, vanilla mobs, other mod entities or non-HIVE explosions.

Recommended setup: use the chunk map to choose the exact centre chunk; place the Anchor in that chunk, run `/hive ward status` and `/hive ward list`, then test the eight surrounding chunks. Keep a second Anchor in reserve only if you intend to expand the protected area with overlapping wards.

## 5. Emergency pause controls

- `/hive infection stop`: stops new autonomous seed placement; existing colonies continue.
- `/hive growth pause`: pauses spread, new seeds, structure growth, siege reclamation and HIVE AI.
- `/hive growth resume`: clears the operator pause. It does not override a powered redstone Control Port.
- `/hive infection start`: resumes autonomous seeding if the server config's `naturalWorldSeeding` switch is enabled.

A HIVE Control Port can be wired to a redstone lever, command block or server alarm circuit. Multiple ports are aggregated: HIVE stays stopped while at least one registered port is powered. Unpower or remove every active port before resuming with the command.

## 6. Performance profile

Start with default values. Important controls in `hive-server.toml`:

| Setting | Default | Server impact |
|---|---:|---|
| `worldSeedIntervalTicks` | 2400 | How often new seed locations are attempted. |
| `worldSeedsPerCycle` | 1 | New seeds per dimension per pass. |
| `worldSeedMinRadius` / `worldSeedMaxRadius` | 32 / 64 | Distance of new seeds from players. |
| `playerSafeRadius` | 24 | Buffer for new growth around online players. |
| `biomassSpreadChance` | 8 | Biomass spread chance denominator. |
| `coreSpreadChance` | 3 | Core spread chance denominator. |
| `coreSiegeSamples` | 24 | Bounded candidate Spore blocks sampled per Core siege pulse. |
| `colonyDomeSamples` | 256 | Candidate positions sampled per dome pass. |
| `colonyDomeConversions` | 6 | Maximum dome conversions per pass. |
| `maxProtectionWards` | 256 | Maximum saved Nullfield Anchors. |
| `maxOrganismsPerNest` | 3 | Local HIVE population cap around a Nest. |
| `maxOrganismsPerColony` | 18 | Wider population cap within a 128-block colony control radius. |

Lower chance denominators and shorter intervals mean faster activity. Increase denominators / intervals to reduce CPU usage. Higher sampling and more active blocks can increase tick time. HIVE does not force-load chunks, but loaded infected areas can still add random-tick and entity AI work.

## 7. Commands for operators

Use `/hive help` in-game. All commands require permission level 2.

```text
/hive infection start
/hive infection stop
/hive infection status
/hive infection list
/hive growth pause
/hive growth resume
/hive growth status
/hive whitelist add <online player>
/hive whitelist remove <online player>
/hive whitelist list
/hive whitelist clear
/hive owner set <online player>
/hive owner clear
/hive ward status
/hive ward list
/hive territory status
/hive territory list
/hive siege status
/hive spore audit
/hive spore scan
/hive spawn crawler
/hive spawn reaper
/hive spawn brute
/hive spawn siegebreaker
```

The spawn commands are test/administration tools, not normal colony progression mechanics.

## 8. Backups and upgrades

Before each HIVE update:

1. Stop the server cleanly.
2. Back up the full world and server configuration.
3. Replace the old JAR on the server and every client with the same new version.
4. Start the server and review the log for missing registry IDs, invalid resources or errors.
5. Verify `/hive whitelist list`, `/hive ward list`, `/hive growth status` and `/hive infection status`.

World state is saved in the world's SavedData. Do not delete the world's `data/` directory during an update; it contains the saved whitelist, Anchor positions, pause state, territory and colony reclamation data.

## 9. Release acceptance

CI verifies source compilation, required resource files, JSON parsing, NeoForge metadata and JAR packaging. It cannot prove the behaviour of every other mod or the server's TPS under your real player load. Use [TEST_PLAN.md](TEST_PLAN.md) to complete the live acceptance run before a public launch.
