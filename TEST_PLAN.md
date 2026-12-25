# HIVE integration test plan

This release contains two runtime systems. Passing CI proves syntax/unit tests and Java compilation only; it does not prove Minecraft gameplay. Run all tests in a disposable copy of the exact 1.21.1 modpack first.

## A. Build and install

- [ ] Lua GitHub Actions workflow passes.
- [ ] Companion NeoForge JAR build passes with Java 21.
- [ ] Install the same JAR on the server and every joining client.
- [ ] Confirm all HIVE items and blocks register without missing texture/model warnings.
- [ ] Confirm the HIVE Crawler and Brute entities register and render with their respective textures/model scaling.
- [ ] Confirm the server starts with the exact installed NeoForge build.

## B. Companion blocks and infection variants

- [ ] Biomass converts only the configured natural and Spore allowlist.
- [ ] Core spreads faster than Biomass and can bud a Nest.
- [ ] Run `/hive spore audit`; confirm configured Spore IDs match the current modpack.
- [ ] Blight converts verified Spore target IDs but does not convert dirt or ordinary terrain.
- [ ] Change the generated server config and verify player radius and growth rates use the new values after restart.
- [ ] Cable grows into adjacent air only when attached to a solid surface.
- [ ] Cable does not grow through fluids, block entities or unloaded chunks.
- [ ] Carapace can be placed, broken and recovered with the expected drop.
- [ ] Growth is restricted to already loaded chunks.
- [ ] A player within 24 blocks of either source or destination pauses growth.
- [ ] Ores, storage, machines, fluids, block entities and unknown mod blocks remain untouched.
- [ ] Compare growth at the modpack's configured randomTickSpeed; verify it is not too slow or too aggressive.

## C. Native Crawler and protected owner

- [ ] Run /hive owner set @p and verify the displayed UUID.
- [ ] Spawn a crawler with /hive spawn crawler.
- [ ] Verify Crawlers and Brutes walk, attack hostile monsters and do not attack their own faction.
- [ ] Verify it does not select the protected owner as a target.
- [ ] Verify they can target a second player after an owner has been registered.\n- [ ] Verify a Brute is rarer and has higher health, armour and damage than a Crawler.
- [ ] Clear the owner and confirm crawlers stop targeting all players.
- [ ] Verify Nest production is capped locally, occasionally produces a Brute and stops during growth pause.\n- [ ] Verify nests grow supported carapace ribs and cable tendrils without replacing existing blocks.\n- [ ] Verify Crawler and Brute drops produce HIVE Ichor.\n- [ ] Verify Core, Blight, Cable, Nest and Carapace recipes craft the intended blocks.
- [ ] Verify HIVE aura never damages players or Crawlers.
- [ ] Verify Blight, Biomass and Core aura effects against hostile monsters.

## D. Persistent world state and emergency port

- [ ] Run /hive growth pause; confirm Biomass, Core, Blight, Cable and Nest stop.
- [ ] Restart the server; confirm the pause remains active.
- [ ] Run /hive growth resume; confirm natural processes resume.\n- [ ] Confirm existing Crawlers and Brutes freeze during pause and resume afterwards.\n- [ ] Verify /hive territory status/list record newly infected chunk coordinates and persist across restart.
- [ ] Place a Control Port and test redstone power/unpower.
- [ ] Test Queen shutdown and resume through the Port.
- [ ] Reboot Queen while shutdown is latched; verify the Port remains powered.
- [ ] Use only one Control Port; multiple ports are not coordinated in this release.

## E. Lua network and Queen

- [ ] Install Queen with installer queen.
- [ ] Create a private 32+ character pairing key.
- [ ] Install a turtle with installer drone and the same key.
- [ ] Run doctor on both.
- [ ] Confirm invalid key or stale/invalid message is rejected.
- [ ] Confirm all devices use protocol V4.
- [ ] Verify the Queen assigns Worker, Builder, Supplier and Soldier roles.
- [ ] Reboot Queen and drones; confirm they re-register.

## F. Player safety and GPS

- [ ] Connect Advanced Peripherals Player Detector to Queen.
- [ ] Register the owner using owner <online-player-name>.
- [ ] Confirm the UUID in players matches the correct account.
- [ ] Confirm a second player is classified as hostile only when UUID resolution succeeds.
- [ ] Set up a four-computer GPS constellation in each Worker dimension.
- [ ] Test gps locate 2 false on each Worker.
- [ ] Confirm Worker waits when owner is unregistered, scan is stale, position is missing or GPS is unavailable.
- [ ] Confirm Worker does not move/convert within the configured 48-block owner exclusion radius.
- [ ] Verify multidimensional Player Detector configuration before operating across dimensions.
- [ ] Confirm companion-mod /hive owner set is also configured; its saved UUID is separate from Queen's Lua owner.

## G. Worker, Builder, Supplier and Sentinel

- [ ] Test one Worker in BIOMASS mode with safe stock blocks, fuel and tool.
- [ ] Verify output chest left, fuel chest behind and correct unloading.
- [ ] Verify it explores bounded sectors and records its route.
- [ ] Verify unknown solid obstacles are not mined.
- [ ] Verify emergency stop and Queen link loss leave it in safe hold.
- [ ] Verify route recovery only after explicit recover <id> authorisation.
- [ ] Test Builder's seven-block relay structure on a clear flat site.
- [ ] Test Supplier with approved fuel and reject non-fuel items.
- [ ] Verify Soldier alerts through display/speaker but does not perform physical attacks.

## H. RAID and shutdown

- [ ] Keep RAID disarmed while validating owner safety.
- [ ] Verify only a confirmed non-owner UUID activates OVERDRIVE.
- [ ] Verify RAID restores the prior mode after the threat clears.
- [ ] Verify detector errors never count as an all-clear.
- [ ] Run Queen shutdown during each role and confirm safe hold.
- [ ] Verify Companion natural growth pauses only when the Control Port is installed/wired, or the mod pause command is also used.
- [ ] Run resume only after the test operator explicitly authorises it.

## Acceptance

Only consider a small private-server trial after the relevant tests pass in the exact modpack. Keep a backup. This is still a development release: it does not yet include a self-sustaining native resource economy, large procedural structures, full territory/chunk management, autonomous chunk loading or a complete suite of native HIVE worker roles.
