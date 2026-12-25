# HIVE standalone branch

Branch: `standalone-hive`  
Module: `standalone-mod/`  
Version: `0.4.0-rc1`  
Target: Minecraft 1.21.1, Java 21, NeoForge 21.1.268+  
Mod ID: `hive`

This module is a standalone world infection. It does not load or call CC:Tweaked, the Queen, turtles, Advanced Peripherals or the Lua pairing protocol.

## Autonomous infection and siege cycle

The server periodically searches selected terrain around active players, only in already-loaded chunks. Ordinary terrain receives Biomass or occasional Cores. At a recognised Spore biomass front, HIVE instead tries to place a Core siege foothold. Siege footholds use a separate saved chunk record, so an earlier ordinary HIVE seed does not permanently prevent a later assault seed in that chunk.

Cores spread Blight into eligible Spore biomass and now perform bounded random-sample siege scans around themselves. They can assimilate eligible Spore blocks within their configurable radius, while skipping block entities, unloaded chunks and the player safety buffer. Brood Nests grow black carapace and cable tendrils, then produce Crawlers, Reapers, Brutes and rare Siege Breakers.

Combat target order:
1. Each HIVE organism periodically scans within its follow range for Proto/Reconstructed Mind-like command nodes and can switch away from ordinary targets to pursue them.
1. Living Spore-namespace entities whose registry paths resemble Hiveminds/Proto Minds.
2. Other living entities registered under the `spore` namespace.
3. Registered hostile players other than the protected owner.
4. Other hostile mobs.

Siege Breakers have heavy attributes and a periodic shockwave that damages only Spore-namespace mobs. Reapers are faster interceptors. Blight damages nearby Spore mobs and converts recognised biomass blocks.

This creates a first proper frontline loop:

world seeding -> Spore-front detection -> HIVE Core foothold -> range-based Blight pressure -> Brood Nest -> Reaper/Siege Breaker assault -> captured biomass -> further expansion

It is intentionally gradual. HIVE never force-loads chunks and does not seed or spread inside the configured player-safe radius.

## Proto Hivemind colony reclamation

While a living Proto is detected, HIVE samples its two documented dome shells (radii 16 and 32) and replaces the five documented biomass wall blocks with HIVE Carapace. It also attempts an outer Core outpost at radius 34–40, subject to loaded terrain and the 24-block player-safe radius.

On Proto/Hivetumor death, HIVE records a persistent reclamation site. The saved site is revisited after restart to reclaim Brain Remnants and nearby Hivemind regrowth structures. Reclaimed Brain Remnants can become HIVE Cores, which then grow Brood Nests, cables and carapace structures.

The 8-block close-range buffer applies only to one-for-one replacement of those explicit Spore dome/remnant blocks. New HIVE structure placement retains the 24-block player-safe radius. Run /hive siege status to see how many colony sites are being tracked.
## Spore compatibility limits

Block compatibility is a curated allowlist plus conservative path-name matching for Spore biomass-like blocks. Hivemind/Proto Mind and Calamity-named blocks are excluded from automatic block conversion; their living Mob entities are prioritised for combat instead. A target entity must be a living Mob in the `spore` namespace for the current targeting implementation to acquire it. Run `/hive spore scan` near the colony to list the loaded Spore entity registry IDs and check whether HIVE recognises any command nodes. Run `/hive spore audit` to check the explicit block IDs against the installed registry; this is not a complete entity/structure audit.

The Siege Breaker currently uses the shared prototype creature model at a larger scale. Actual Phroto Mind weak-point logic, guaranteed boss shutdown, structure-level destruction, strategic scouting/path planning and fully tested Spore 2.2.0j integration remain future work.

## Build and download

- **Direct JAR:** [downloads/HIVE-Standalone-NeoForge-1.21.1.jar](downloads/HIVE-Standalone-NeoForge-1.21.1.jar)
- Workflow: https://github.com/Gonduner/HIVE/actions/workflows/standalone-hive.yml
- Each successful build also uploads a temporary Actions artifact.
- Build locally: `gradle --no-daemon -p standalone-mod clean build`.

The workflow copies the freshly built JAR into `downloads/` only after compilation and metadata verification succeed.

The standalone and previous companion JAR both use mod ID `hive`. Install one or the other, never both.
