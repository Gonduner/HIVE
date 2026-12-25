# HIVE 1.0.0-rc1 — Standalone Server Acceptance Test Plan

This plan is for the standalone NeoForge mod on Minecraft 1.21.1. Run it in a **copied world** with the exact production modpack. Keep a backup before each test stage.

A successful CI build proves Java compilation, static content validation, JSON parsing, metadata packaging and JAR publication. It does **not** prove multiplayer balance, live Spore compatibility or sustained TPS.

## A. Automated build and content checks

- [ ] GitHub Actions standalone build passes.
- [ ] Gradle `validateHiveContent` passes for every registered block, item and entity.
- [ ] Every block has blockstate, block model, item model, translation, loot table and recipe.
- [ ] Every non-block item has an item model and translation.
- [ ] Every entity has a translation and entity loot table.
- [ ] All JSON resource files parse successfully.
- [ ] JAR contains `META-INF/neoforge.mods.toml` with expected mod ID/version.
- [ ] Published JAR is the same version installed on server and clients.

## B. Clean installation

- [ ] Start a fresh 1.21.1 Java 21 NeoForge server with HIVE installed.
- [ ] Join from a matching client with the same JAR.
- [ ] Confirm no missing registry, missing model, missing texture, missing loot table or recipe errors.
- [ ] Confirm HIVE blocks, HIVE Ichor, all four organisms and all custom block items appear in creative inventory.
- [ ] Verify all recipes in a survival crafting table, especially Nullfield Anchor and Control Port.
- [ ] Confirm an existing world can load with HIVE enabled after a full backup.

## C. Autonomous infection and structure growth

- [ ] Confirm natural seed placement after a default 2,400-tick interval near active players.
- [ ] Confirm seeds appear only in already-loaded chunks and stay outside the configured 24-block player buffer.
- [ ] Confirm no new natural seeds appear in a dimension with no online players.
- [ ] Confirm `/hive infection stop` stops new seeds without stopping existing colonies.
- [ ] Confirm `/hive infection start` resumes natural seeding if enabled in config.
- [ ] Confirm `/hive growth pause` stops block conversion, Nest/Spire/Bastion growth, siege reclamation and organism AI.
- [ ] Confirm growth resumes only after the manual pause and any redstone stop are cleared.
- [ ] Confirm Biomass, Core, Blight and Vein only convert their allowlisted targets.
- [ ] Confirm no ores, block entities, fluids, chests, machines or unknown mod blocks are converted.
- [ ] Confirm Core can bud a Nest and Resonance Spire over time.
- [ ] Confirm Nest can grow cable/carpace and Bastion structures.
- [ ] Verify `maxOrganismsPerNest` and `maxOrganismsPerColony` limit population around dense Nest clusters.
- [ ] Verify spires stop at the configured eight-segment hard cap.
- [ ] Confirm no automatic spread or structure growth occurs inside a Nullfield ward.

## D. Whitelist, combat and player safety

- [ ] With an empty whitelist, confirm HIVE organisms can target non-creative unwhitelisted players.
- [ ] Add owner using `/hive whitelist add <online player>`; verify HIVE stops targeting them immediately.
- [ ] Add a second trusted player and verify both are protected.
- [ ] Restart the server and verify whitelist UUIDs persist.
- [ ] Change a whitelisted player's username on a test account (where practical) and confirm UUID-based protection remains.
- [ ] Remove a player using `/hive whitelist remove <online player>`; verify they become a valid target again outside wards.
- [ ] Test `/hive whitelist clear` and confirm all player targets are re-enabled.
- [ ] Confirm HIVE area pulses never damage players.
- [ ] Confirm Crawlers, Reapers, Brutes and Siege Breakers do not attack other HIVE organisms.
- [ ] Confirm HIVE creatures prioritise detected Spore command entities and attack other Spore mobs as expected.
- [ ] Verify each organism drops HIVE Ichor with the intended loot count.

## E. Nullfield Anchor protection and ownership

- [ ] Craft the Anchor with exactly 4 Echo Shards, 4 Netherite Scraps and 1 Diamond Block.
- [ ] Place it and verify automatic ownership is assigned to the placing player.
- [ ] Test the anchor's centre chunk and all eight neighbouring chunks.
- [ ] Test just outside each of the 3×3 coverage edges; those chunks should not be protected by that anchor.
- [ ] Test HIVE seed placement, spread, structures, siege replacement and damage pulses inside the ward.
- [ ] Verify HIVE organisms entering the ward are discarded and cannot target entities inside it.
- [ ] Verify existing HIVE blocks are not deleted merely by placing an Anchor.
- [ ] Verify a non-owner cannot break the Anchor.
- [ ] Verify the recorded owner can break it and receive the block drop.
- [ ] Verify an operator can remove another player's Anchor.
- [ ] Verify pistons cannot move/pull the Anchor.
- [ ] Verify ward coverage and owner persist through server restart.
- [ ] Verify breaking the Anchor removes the ward record after restart.
- [ ] Verify overlapping wards still cover shared chunks after one Anchor is removed.
- [ ] Verify an Anchor in one dimension does not protect the same coordinates in another dimension.
- [ ] Test the configured maximum ward count and the message/drop when that limit is reached.

## F. Emergency redstone Control Ports

- [ ] Craft and place a Control Port.
- [ ] Power it and verify HIVE growth/AI pauses.
- [ ] Unpower it and verify the redstone stop clears.
- [ ] Place two Control Ports; power both.
- [ ] Unpower the first and confirm HIVE remains stopped while the second is powered.
- [ ] Remove one powered port and confirm the other port continues to hold the stop.
- [ ] Restart with a port powered and verify its saved power source is reconciled when the chunk loads.
- [ ] Verify `/hive growth resume` does not override an active powered port.

## G. Spore siege and reclamation

- [ ] Run `/hive spore audit` in the exact Spore version and review missing block IDs.
- [ ] Run `/hive spore scan` near a colony and confirm loaded mob IDs and recognised command nodes.
- [ ] Verify Core outposts only use loaded eligible surface terrain and respect wards/player buffers.
- [ ] Verify only the five configured dome wall blocks are replaced by Carapace.
- [ ] Verify Brain Remnants and regrowth blocks are reclaimed after Proto/Hivetumor death.
- [ ] Restart during reclamation and confirm saved colony sites resume processing.
- [ ] Verify dome conversion is gradual and does not force-load chunks.
- [ ] Verify HIVE doesn't convert unknown Spore blocks or block entities.

## H. Dedicated-server performance and multi-player run

- [ ] Run a small server with 2–4 players and default config for at least one hour.
- [ ] Record baseline TPS/MSPT with no HIVE colonies.
- [ ] Repeat with one active colony and compare TPS/MSPT.
- [ ] Repeat with multiple active colonies and note loaded HIVE mob counts.
- [ ] Confirm no chunk tickets are created by HIVE.
- [ ] Restart repeatedly and verify no persistent state loss or command errors.
- [ ] Test with the production chunk loader, map, storage and performance mods enabled.
- [ ] Confirm player-safe radius and wards remain respected during movement between chunks.

## I. Release decision

- [ ] All sections A–G pass.
- [ ] Section H meets the server's TPS budget under expected player load.
- [ ] Server owner confirms the experience is balanced and not too aggressive.
- [ ] Full world backup and rollback JAR are available.

Do not describe the mod as production-stable until the real server acceptance tests are completed. The current branch is a feature-complete release candidate, not a substitute for testing on your exact modpack.
