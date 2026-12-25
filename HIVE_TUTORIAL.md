# HIVE Player Tutorial — Start, Survive and Defend

This guide is for **HIVE 1.0.0-rc1**, the feature-complete standalone release candidate for Minecraft 1.21.1. HIVE is an autonomous techno-organic infection: it seeds the world, spreads black biomass, builds structures and creates hostile organisms. This branch does not need CC:Tweaked, turtles or a Queen computer.

## 1. Install HIVE

1. Make a backup of your world or create a disposable test world.
2. Confirm that the instance is Minecraft **1.21.1**, runs **Java 21**, and uses **NeoForge 21.1.268 or a compatible 21.1.x build**.
3. Download `downloads/HIVE-Standalone-NeoForge-1.21.1.jar` from this repository's `standalone-hive` branch.
4. Put the JAR in the server's `mods` folder. Put the same JAR in every player's client `mods` folder.
5. Start the server and join once. HIVE creates its server configuration at `<world>/serverconfig/hive-server.toml`.
6. Do not install the older HIVE companion JAR at the same time. Both JARs use the mod ID `hive` and will conflict.

All HIVE commands require operator permission level 2. Run `/hive help` in-game to see the command groups.

## 2. Start the infection

Natural seeding is enabled by default. After the server is running and players are exploring:

1. HIVE checks around online players every 2,400 ticks by default (about two minutes).
2. It tries to place one new seed per dimension per pass, at a distance of 32–64 blocks from a player.
3. Ordinary terrain usually receives Biomass, with occasional Cores. At a recognised Spore biomass front, HIVE favours a Core foothold.
4. Existing Biomass and Cores spread only through loaded chunks. Cores can grow Brood Nests; Nests can grow cables and carapace, deploy defensive Bastions, and produce Crawlers, Reapers, Brutes and rare Siege Breakers.
5. Resonance Spires grow upwards from Cores. Bastions attack nearby hostile monsters and Spore mobs, but never attack players.

Check the system with:

```text
/hive infection status
/hive territory status
/hive growth status
/hive spore audit
```

Useful distinctions:

- `/hive infection stop` stops **new autonomous seed placement**. Existing HIVE colonies continue to spread.
- `/hive infection start` resumes natural seed placement, provided it is enabled in the server config.
- `/hive growth pause` pauses HIVE spread, seeding, structure growth, siege reclamation and organism AI.
- `/hive growth resume` resumes those systems. A redstone stop from a HIVE Control Port remains independently active.

To slow the infection, increase `worldSeedIntervalTicks`, reduce `worldSeedsPerCycle`, or increase the spread chance denominators in the server config. Do not set every rate to its minimum on a live server unless you want a fast takeover.

## 3. Understand player hostility and the whitelist

**HIVE is hostile to all players by default.** Do this before allowing people to explore near HIVE colonies:

1. Make the intended safe players join the server.
2. As an operator, run `/hive whitelist add <online player>` for each one.
3. Check the saved list with `/hive whitelist list`.
4. A whitelisted player's UUID is saved, so changing their Minecraft username does not remove their protection.
5. Use `/hive whitelist remove <online player>` to remove one player. That player becomes a valid HIVE target outside Nullfield areas.
6. Use `/hive whitelist clear` only when you intend to make every player hostile again; it also clears the legacy owner entry.

The add/remove command uses Minecraft's online-player selector, so the target player must be online when you run it. The older `/hive owner set <online player>` and `/hive owner clear` commands remain available as a single-player compatibility shortcut. Explicit whitelist entries are separate from that legacy owner.

## 4. Protect a base with a Nullfield Anchor

The **HIVE Nullfield Anchor** protects a 3×3 square of chunks centred on the chunk where it is placed.

- Coverage: the anchor's chunk plus the eight chunks directly around it.
- Size: 48×48 blocks, regardless of the anchor's exact block position inside its centre chunk.
- Protection applies only in the dimension where the anchor is placed.
- HIVE cannot place natural seeds, spread into the area, grow structures there, damage mobs with its area pulses there, or reclaim Spore dome blocks there.
- HIVE organisms that cross into the protected chunks are suppressed and removed; they cannot keep chasing players through the ward.
- Whitelisted players remain safe everywhere, not just inside the ward.
- Anchor locations and owners are saved in world data and survive restarts.

### Craft the Nullfield Anchor

The recipe is deliberately expensive:

```text
E N E
N D N
E N E

E = Echo Shard
N = Netherite Scrap
D = Diamond Block
```

In a crafting table, use this exact 3×3 pattern.

Then:

1. Choose the centre chunk of the base you want to protect.
2. Place the Nullfield Anchor anywhere inside that chunk. It automatically binds to the player who placed it.
3. Check `/hive ward status` while standing in the area. It should report that your location is protected.
4. Use `/hive ward list` to see the owner, dimension and centre chunk of every registered anchor.
5. Keep the anchor in place. Breaking or removing it turns off its protection and removes its saved claim.

A ward protects the area from **HIVE**, not from other players, vanilla mobs, Spore, explosions caused by other mods, or every possible modded hazard. It does not erase HIVE blocks that were already inside the area; it prevents further HIVE changes and area damage while the ward is active. The block is extremely blast-resistant, but server operators should still keep backups.

The world can store up to 256 anchors by default. This limit can be changed with `maxProtectionWards` in the server config.

### Emergency Control Port recipe

The HIVE Control Port provides a redstone-controlled global pause. Craft it with redstone, copper and an Echo Shard:

```text
Redstone  Copper Ingot  Redstone
Copper    Echo Shard    Copper
Redstone  Copper Ingot  Redstone
```

When any registered Control Port receives a redstone signal, HIVE growth and organism AI are paused. Multiple ports work together; removing or unpowering one does not override another powered port. An operator must still run `/hive growth resume` after the redstone stop clears.

## 5. Defend against an established HIVE colony

1. **Secure people first.** Whitelist your team and build a Nullfield-protected base before approaching a colony.
2. **Find the source.** Look for glowing Cores, Brood Nests, cable tendrils and tall Resonance Spires. Cores are the main spreading anchors.
3. **Stop escalation if needed.** Use `/hive infection stop` to stop new seeds. Use `/hive growth pause` for a full temporary stop while you prepare.
4. **Break the growth anchors.** Destroy exposed Cores and Nests outside protected areas. Bastions can damage nearby hostile mobs and Spore organisms; do not approach them as if they were decorative blocks.
5. **Use terrain and distance.** Keep the fight away from your base, and place a Nullfield Anchor before moving storage or important machines into a contested region.
6. **Check the saved territory.** `/hive territory status` shows tracked infection chunks. `/hive territory list` prints a limited preview.
7. **Resume carefully.** After the area is safe, run `/hive growth resume`; use `/hive infection start` only if you also want autonomous new seeds again.

A Nullfield Anchor prevents HIVE from spreading into its 3×3 chunk area, but it does not function as a weapon or delete a colony around its perimeter. Players must still deal with existing organisms and growth outside the protected chunks.

## 6. Spore colony tools

HIVE recognises certain Spore biomass blocks and living Spore-namespace mobs. It prioritises recognised Proto/Reconstructed Mind-like command entities, and Siege Breakers can weaken a Proto target while attacking it.

Use:

```text
/hive spore audit
/hive spore scan
/hive siege status
```

- `spore audit` checks configured explicit Spore block IDs against the block registry actually loaded by the current modpack.
- `spore scan` lists loaded Spore Mob entity IDs within 96 blocks of the command source and reports recognised command nodes.
- `siege status` reports saved Proto/Hivetumor reclamation sites.

These are compatibility diagnostics, not a guarantee that every Spore structure, boss or Calamity in every Spore release is supported. HIVE's dome conversion is gradual and restricted to recognised block IDs. Test it against your exact Spore version in a copied world.

## 7. Full command reference

All commands below require operator permission level 2.

| Command | Purpose |
|---|---|
| `/hive help` | Prints the main command groups. |
| `/hive infection start` | Resume autonomous natural seed placement. |
| `/hive infection stop` | Stop new natural seeds; existing colonies continue. |
| `/hive infection status` | Show seeding state and territory counts. |
| `/hive infection list` | List HIVE strains, structures and organisms. |
| `/hive growth pause` | Pause spread, seeding, structure growth, siege work and HIVE AI. |
| `/hive growth resume` | Resume HIVE systems unless the redstone stop is active. |
| `/hive growth status` | Show whether HIVE systems are active or paused. |
| `/hive whitelist add <online player>` | Add a player UUID to the persistent whitelist. |
| `/hive whitelist remove <online player>` | Remove a player UUID from the whitelist. |
| `/hive whitelist list` | List all whitelisted UUIDs and names. |
| `/hive whitelist clear` | Clear the whitelist and legacy owner; all players become hostile. |
| `/hive owner set <online player>` | Set the legacy single protected owner. |
| `/hive owner clear` | Clear only the legacy owner; explicit whitelist entries remain. |
| `/hive ward status` | Show anchor count and whether your current location is protected. |
| `/hive ward list` | List Nullfield anchors, dimensions, owners and centre chunks. |
| `/hive territory status` | Show tracked infected chunks, checked seed chunks and ward count. |
| `/hive territory list` | Show up to 20 recorded infected chunk coordinates. |
| `/hive siege status` | Show persistent Spore colony reclamation sites. |
| `/hive spore audit` | Check configured Spore block IDs. |
| `/hive spore scan` | Scan loaded Spore Mob entities near the command source. |
| `/hive spawn crawler` | Spawn a Crawler for testing. |
| `/hive spawn reaper` | Spawn a Reaper for testing. |
| `/hive spawn brute` | Spawn a Brute for testing. |
| `/hive spawn siegebreaker` | Spawn a Siege Breaker for testing. |

## 8. Server configuration and performance

After the first launch, edit:

```text
<world>/serverconfig/hive-server.toml
```

Important settings include:

| Setting | Default | What it controls |
|---|---:|---|
| `naturalWorldSeeding` | `true` | Master config switch for autonomous new seeds. |
| `worldSeedIntervalTicks` | `2400` | Interval between seed passes. |
| `worldSeedMinRadius` / `worldSeedMaxRadius` | `32 / 64` | Player distance for new seeds. |
| `worldSeedsPerCycle` | `1` | Maximum new seeds per dimension per pass. |
| `playerSafeRadius` | `24` | Buffer used for new growth and seed placement around players. |
| `colonySiegeIntervalTicks` | `40` | Interval between colony dome assimilation passes. |
| `colonyDomeSamples` | `256` | Number of bounded dome positions sampled per pass. |
| `colonyDomeConversions` | `6` | Maximum recognised dome blocks converted per pass. |
| `colonyReplacementPlayerBuffer` | `8` | Close-range buffer for one-for-one dome/remnant replacement. |
| `maxProtectionWards` | `256` | Maximum recorded Nullfield Anchors in one world. |
| `maxOrganismsPerNest` | `3` | Maximum HIVE organisms within a Nest's 72-block local territory. |
| `maxOrganismsPerColony` | `18` | Wider cap on the number of HIVE organisms within 128 blocks of a Nest. |
| `maxTrackedChunks` | `10000` | Maximum infection chunk coordinates stored. |
| `maxSeededChunks` | `10000` | Maximum chunk coordinates remembered as checked for seeding. |

Higher sample counts and more frequent spread can increase server load. HIVE does not force-load chunks, and its scheduled world scans are bounded. Random-tick activity still depends on the loaded area and the world's random tick speed. For multiplayer, start with defaults and increase activity gradually while monitoring server TPS.

## 9. Dedicated-server release checklist

Before inviting players to a long-running world:

1. Back up the entire world and server config.
2. Install the same HIVE JAR on the server and all clients.
3. Start a copied world and confirm there are no registry, missing-model, recipe or loot-table errors in the log.
4. Whitelist the server owner and every trusted player before they explore.
5. Craft and test a Nullfield Anchor; test its centre chunk, all eight neighbouring chunks and the chunk boundary outside the ward.
6. Confirm a non-owner cannot break the anchor, while its owner and an operator can.
7. Test a restart with whitelist entries, wards and a powered Control Port saved.
8. Test the infection at default rates for at least one full play session before increasing config rates.
9. Test Spore interactions in a copied world before enabling an active colony war on a public server.

See [TEST_PLAN.md](TEST_PLAN.md) for the full acceptance matrix.

## 10. Important limitations

- This is a release candidate. A successful CI build confirms compilation, resource validation and JAR packaging, not full in-game balance, multiplayer load or compatibility with every mod.
- HIVE does not load chunks to reach remote colonies.
- A Nullfield Anchor protects against HIVE systems only. It is not a universal region-claim or anti-grief mod.
- Existing HIVE blocks are not automatically deleted by placing an anchor.
- The Spore detection system relies on registry IDs and supported entity classes; some bosses or addon mobs may need additional compatibility work.
- Back up worlds before testing infection, siege reclamation or other mods that alter blocks.
