# HIVE 3.0.0-rc3 – Required test plan

Do not deploy to a valuable survival world until these tests pass in a backup or disposable copy of the exact 1.21.1 modpack.

## Stage A – installation and cryptography

- [ ] Install the Queen with installer queen.
- [ ] Create a unique 32+ character pairing key.
- [ ] Install one turtle with installer drone and enter the same key.
- [ ] Run doctor on both devices.
- [ ] Confirm missing key or incorrect key prevents communication.
- [ ] Confirm Queen installer downloads hive_raid.lua and doctor checks it.
- [ ] Confirm all devices use protocol V4 and old V3 devices do not join.
- [ ] Confirm the public repository contains no hive_secret.txt.
- [ ] Confirm GitHub Actions Lua 5.2 syntax, crypto, common-library and RAID tests pass.
- [ ] Build the companion NeoForge mod successfully in GitHub Actions.
- [ ] Install the companion JAR on the server and every client; confirm both HIVE blocks appear in the creative tab.

## Stage B – network and role registration

- [ ] Start Queen; verify network online.
- [ ] Start one turtle; verify it is assigned WORKER.
- [ ] Add a second turtle; verify BUILDER.
- [ ] Add a third turtle; verify SUPPLIER.
- [ ] Add a fourth turtle; verify SOLDIER.
- [ ] Reboot Queen and verify drones re-register.
- [ ] Reboot a turtle and verify it re-registers with its saved ID/role.
- [ ] Change a role using role <id> <role> and verify the drone exits its old role and launches the new one.
- [ ] Interrupt a Worker away from base, reboot without moving it, verify it waits, then authorize recover <id> and confirm it returns along the saved route.

## Stage C – owner whitelist and player detection

- [ ] Connect Player Detector to Queen.
- [ ] Bring the owner online and run owner <username>.
- [ ] Run players; verify exactly one owner UUID is marked protected.
- [ ] Have a second test player join; verify it is listed as hostile only if its UUID resolves.
- [ ] Change the owner's username (if possible) and confirm UUID matching still protects the same account.
- [ ] Test detector range and cross-dimensional settings; verify players outside detector visibility are not silently assumed to be scanned.
- [ ] Set up a four-computer GPS constellation in the Worker dimension and keep its hosts loaded.
- [ ] Run gps locate 2 false on the Worker; verify it returns coordinates.
- [ ] Confirm doctor reports a valid GPS fix on the Worker.
- [ ] With owner online, confirm Worker reports OWNER_SAFE_HOLD if Player Detector scan or GPS is unavailable.
- [ ] Stand within 48 blocks of the Worker; confirm it holds and performs no movement or block conversion.
- [ ] Move outside the 48-block radius; confirm it resumes after the next fresh Player Detector scan.
- [ ] Test with owner in a different dimension; confirm multidimensional detection reports the correct dimension and Worker does not treat the owner as nearby in its configured dimension.
- [ ] Test an incomplete owner record (UUID visible but coordinates unavailable); confirm Worker holds rather than assuming safe.
- [ ] Arm RAID with only the owner online; confirm OVERDRIVE does not activate.
- [ ] Join with a second test player whose UUID resolves; confirm RAID activates OVERDRIVE.
- [ ] Confirm RAID returns to the previous mode after the second player leaves.
- [ ] Confirm RAID disarm restores the previous mode even while the second player is online.
- [ ] Confirm a detector error does not falsely count as an all-clear.

## Stage D – Worker in BIOMASS mode

- [ ] Keep mode at BIOMASS.
- [ ] Give Worker a stack of black HIVE palette blocks.
- [ ] Put material chest directly left and fuel chest directly behind.
- [ ] In a disposable patch, place a single known Spore biomass block in front.
- [ ] Confirm the Worker replaces it with a black HIVE palette block.
- [ ] Test minecraft:mycelium and sculk targets separately.
- [ ] Test regions_unexplored:sandy_grass; confirm it clears as vegetation, not infection.
- [ ] Place a protected unknown block ahead; confirm Worker stops that sector instead of digging it.
- [ ] Confirm it returns to base, unloads salvage, preserves palette/tool/fuel, and saves worker_stats.txt.
- [ ] Confirm the next run advances to a new spiral sector after a completed sector.
- [ ] Confirm a blocked sector is recorded and the Worker does not repeatedly wander indefinitely.
- [ ] With the companion mod installed, convert a Spore block into hive:hive_biomass and confirm it begins spreading within loaded chunks.
- [ ] Confirm HIVE Biomass only replaces the natural/Spore allowlist.
- [ ] Place a chest, machine, ore, block entity and unknown mod block next to HIVE Biomass; confirm none are replaced.
- [ ] Confirm natural growth pauses when any player is within 24 blocks of the source or target.
- [ ] Confirm growth does not force-load an adjacent unloaded chunk.
- [ ] Place a HIVE Emergency Control Port below the Queen, trigger Queen `shutdown`, and confirm block growth pauses.
- [ ] Run Queen `resume` and confirm natural growth resumes.
- [ ] Reboot the Queen while the emergency latch is active and confirm the redstone output remains powered.
- [ ] Compare HIVE Biomass and HIVE Core growth in an isolated test patch.
- [ ] Confirm Biomass damages/withers hostile Monster entities within 2 blocks.
- [ ] Confirm HIVE Core damages/withers hostile Monster entities within 4 blocks.
- [ ] Confirm player entities are never damaged by either aura.
- [ ] Confirm the emergency growth pause also disables the mob corruption field.

## Stage E – emergency shutdown

- [ ] While Worker is patrolling, run shutdown on Queen.
- [ ] Confirm Worker stops digging and freezes in place at its next control check.
- [ ] Confirm Builder stops placing blocks and holds when owner safety cannot be verified.
- [ ] Confirm Soldier stops on both HIVE_STOP and ACK(emergencyStop=true).
- [ ] Confirm Supplier stops moving inventory.
- [ ] Confirm Soldier stops its monitoring role.
- [ ] Reboot a drone while emergency is latched; confirm it enters safe hold.
- [ ] Run resume; confirm drones re-register and restart assigned roles.
- [ ] Disconnect Queen or take it out of range; confirm mobile roles stop when the heartbeat lease expires.

## Stage F – Builder and Supplier

- [ ] Give Builder at least seven approved dark blocks and place it at an open build site.
- [ ] Confirm it builds the relay node without trapping itself.
- [ ] Place Supplier between a fuel input chest and output chest.
- [ ] Put only coal/charcoal in input; confirm output receives fuel.
- [ ] Put a non-fuel item in Supplier input in a disposable test and verify it is not transferred as fuel.

## Stage G – OVERDRIVE mode

- [ ] Only after BIOMASS mode passes, back up the disposable world.
- [ ] Run `mode overdrive confirm`.
- [ ] Confirm known biomass and configured natural terrain are converted on all six faces.
- [ ] Confirm stone, ores, chests, machines, unknown blocks and structures remain protected.
- [ ] Confirm the Worker patrol limit increases from 4 to 8 and it has enough fuel/material.
- [ ] Confirm the companion mod's natural spread is separate from the Queen's Worker mode and remains limited to its own safe allowlist.
- [ ] Run `mode off`; confirm no conversion occurs.

## Stage H – WORLD mode and backup

- [ ] Only after BIOMASS mode tests pass, take a second world backup.
- [ ] Run mode world confirm in the disposable test area.
- [ ] Confirm only the configured natural-terrain allowlist is replaced.
- [ ] Confirm stone, ore, chests, machines, unknown blocks and structures remain protected.
- [ ] Run mode off; confirm infection conversion stops.

## Acceptance

HIVE may be considered suitable for a small private-server trial only after all applicable tests pass, especially owner identification, emergency shutdown, Worker return/unload, and recovery after a Queen reboot.

A successful syntax/crypto CI run is not proof of correct Minecraft behaviour. Re-run the in-game tests after changing the modpack, peripheral setup, block allowlist or scripts.
