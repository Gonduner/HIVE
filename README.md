# HIVE – Autonomous Techno-Organic Colony

**Release:** 3.0.0-rc3  
**Target:** Minecraft 1.21.1 / CC:Tweaked 1.122.0 / CraftOS 1.9  
**Mod environment:** NeoForge with Connector, Advanced Peripherals 0.8.2a, Regions Unexplored, Spore and Create/Aeronautics.

HIVE is a Ravager-inspired techno-organic machine infection. Its visual language is black matter, blackstone, industrial blocks and chain-like cable elements. It competes with the Spore infection by replacing selected hostile biomass with black HIVE material, expanding a persistent patrol territory and building dark relay structures.

This is a **release candidate**, not a certified production build. CI parses all Lua files and runs cryptography, shared-library and RAID-state tests. Turtle movement, block registry IDs, Player Detector range, chunk loading, inventory logistics, owner exclusion and emergency behaviour still require live testing in the exact modpack.

## What this release does

- A central Queen maintains persistent drone records and a saved owner UUID.
- The Queen assigns WORKER, BUILDER, SUPPLIER and SOLDIER roles.
- A Worker explores a persistent square-spiral sequence of rectangular sectors.
- In BIOMASS mode the Worker replaces whitelisted Spore/mycelium/sculk blocks with HIVE Biomass carried in its inventory.
- In WORLD mode it additionally replaces a short, explicit list of natural terrain blocks.
- The optional NeoForge companion mod adds real HIVE Biomass and HIVE Core blocks. Biomass spreads slowly; a Core spreads faster and can convert up to two adjacent targets during a successful growth tick.
- HIVE Biomass and Cores project a corruption field against nearby hostile monsters: ordinary biomass deals minor magic damage and Wither; Cores have a stronger, wider field. Player entities are excluded from this effect.
- OVERDRIVE mode converts all six faces around a patrol cell, also replaces configured natural terrain, uses shorter cycle pauses and expands the Worker sector limit from 4 to 8.
- The optional RAID protocol automatically switches the colony into OVERDRIVE when the Player Detector confirms a non-owner player, then restores the previous infection mode after the threat clears.
- Low, whitelisted vegetation (including Regions Unexplored sandy_grass) can be cleared as a movement obstruction.
- A Builder can construct a small black relay node.
- A stationary Supplier transfers fuel from an input chest to an output chest.
- A Soldier acts as a sentry: it displays Queen-reported hostile player alerts and can use an attached speaker for a warning sound.
- Queen commands support an owner UUID whitelist, infection-mode changes, optional automatic RAID escalation, role reassignment, authorized Worker route recovery and a latched emergency stop.
- Rednet messages are signed with HMAC-SHA256 using a secret stored locally on the Queen and drones. Messages are authenticated, not encrypted.
- A diagnostic program checks files, modem, HTTP, key and optional Player Detector hardware.
- startup.lua is installed on both types of device. After reboot, it starts the Queen on computers and the drone supervisor on turtles.

## Important limits – read before server deployment

This is not yet a completely self-sustaining or fully autonomous infection.

- **No physical PvP attacks are enabled.** The Soldier is a detection/alert sentinel only. CC:Tweaked's turtle.attack() attacks an entity in front of the turtle but does not let Lua select an entity by UUID. HIVE therefore does not issue blind attacks that could hit the protected owner or another nearby entity. The companion block aura targets Minecraft hostile Monster entities only; it does not target player entities.
- The companion block spreads only inside loaded chunks and only into a strict allowlist of natural terrain and Spore biomass. It never replaces containers, block entities, ores, machines or unknown blocks.
- Natural spread pauses within 24 blocks of every player, not only the owner. This is a conservative buffer, not a guarantee against lag or a player walking into an already infected area.
- Place the HIVE Emergency Control Port under the Queen computer and connect its redstone output (default bottom side) to make the Queen's shutdown/resume commands pause and resume natural block growth.
- The companion mod does not infect unloaded chunks. The Queen's emergency shutdown pauses natural growth when the Emergency Control Port is installed and wired; without it, use the mod's `/hive growth pause` command as well as the Queen stop. HIVE still does not mine its own coal, craft replacement blocks, manufacture turtles or replicate itself yet. Fuel and growth blocks must be supplied.
- The Supplier only transfers approved fuel items between two chests. It is not a fuel generator.
- The Builder currently makes a small starter relay node, not a complete megastructure or cable network.
- Worker sector navigation is still local relative movement with a recorded return path, not GPS/world-coordinate mapping. GPS is used only for the owner-proximity check. Obstacles outside the allowlist stop a sector; complex caves, cliffs, fluids and moving ships are not safe test terrain.
- WORLD mode replaces only listed dirt/sand/gravel/clay-like blocks. It intentionally does not mine stone, ores, containers, machines, chests or unknown blocks.
- Player detection is only as complete as the Advanced Peripherals Player Detector configuration and its range. Do not treat a detector that cannot see a player as proof that no player is nearby.

Do not deploy the release candidate on a valuable live base without completing the test plan in TEST_PLAN.md and taking a world backup.

## Roles

| Role | Current responsibility |
|---|---|
| QUEEN | Registration, saved memory, player scan, roles, infection mode and emergency stop |
| WORKER | Sector patrol, biomass conversion, low vegetation clearing, salvage unloading and refuelling |
| BUILDER | One small dark relay/shelter structure |
| SUPPLIER | Stationary fuel chest relay |
| SOLDIER | Hostile-player alert display and optional speaker warning; no attacks |

New turtles are assigned in this order: WORKER, BUILDER, SUPPLIER, SOLDIER, then the sequence repeats with WORKER as the fallback.

## Infection modes

The Queen terminal supports:

- mode biomass – converts only configured Spore biomass, infested blocks, mycelium and sculk targets.
- mode world confirm – also converts the explicitly configured natural terrain allowlist. This is destructive and should only be enabled in a disposable, backed-up world.
- mode overdrive confirm – combines configured biomass and natural-terrain targets, converts the floor, ceiling and four horizontal faces at each cell, and expands the Worker search radius to 8 sectors. This is highly destructive.
- mode off – disables block conversion.

The optional RAID protocol is disarmed by default. Use `raid arm` to let a confirmed non-owner UUID trigger OVERDRIVE automatically. It returns to the previous mode after the detector reports no hostile players. Use `raid disarm` to cancel this behaviour. A missing or failed detector scan does not count as an all-clear. Low-vegetation route clearing remains available.

Every Worker needs approved palette blocks in its inventory:

- minecraft:black_concrete
- minecraft:blackstone
- minecraft:polished_blackstone_bricks

The first available block in that palette is used to replace a conversion target. With the companion mod installed, stock Workers with `hive:hive_biomass` first so converted blocks can spread naturally. Vanilla black concrete/blackstone remain fallbacks. If a Worker has no palette block, it refuses to dig the target.

The Builder prefers `hive:hive_core` when it is available. Cores are brighter, tougher growth anchors and are useful for starting an infection patch.

## Player whitelist and detection

The Queen stores one protected player UUID in hive_memory.txt. The UUID is registered from an online player's name using the Advanced Peripherals player_detector.

Queen commands:

    owner <online-player-name>
    owner clear
    players

Only an exact UUID match is marked protected. Other players with a resolved UUID are classified as hostile and reported to Soldiers. If the detector cannot resolve a UUID, the player remains unverified rather than being treated as a confirmed target.

The owner whitelist protects the player from HIVE classification and RAID escalation. RAID escalates terrain conversion; it does not use physical attacks. The Soldier remains a warning sentinel.

For detection across dimensions, Advanced Peripherals requires its multidimensional player-detection configuration to be enabled and its maximum range set appropriately. Verify the setting in your installed Advanced Peripherals server config; do not assume the Queen can see every dimension by default.



## Owner proximity exclusion (Worker safety)

The protected player UUID is not just a hostile-classification exception. When the owner is online, every Worker also checks a configurable personal-space radius before block conversion, forward movement and return-path movement.

Default settings in hive_config.lua:

- Dimension: minecraft:overworld
- Radius: 48 blocks
- Maximum Player Detector scan age: 5 seconds

The Worker requires:
1. An owner UUID registered on the Queen.
2. A successful, recent Player Detector scan.
3. The owner's position and dimension from Advanced Peripherals.
4. A valid CC:Tweaked GPS fix for the Worker if the owner is online in the Worker dimension.

If any required information is missing or stale, the Worker waits without moving or converting. This is deliberately fail-closed. It may make Workers wait until the owner is registered and GPS is working.

This reduces accidental conversion near the owner but is not a mathematical guarantee: player positions update on a scan interval, and server lag or detector range/configuration can delay information. Keep the 48-block radius (or increase it) and complete the owner-safety tests before multiplayer use. Physical PvP attacks remain disabled.

## Queen command console

Run help on the Queen to list commands.

    status
    players
    owner <username>
    owner clear
    mode biomass
    mode world confirm
    mode overdrive confirm
    raid arm
    raid disarm
    raid status
    mode off
    role <computer_id> WORKER
    role <computer_id> BUILDER
    role <computer_id> SUPPLIER
    role <computer_id> SOLDIER
    recover <computer_id>
    shutdown
    resume
    help

shutdown saves the emergency latch before broadcasting the stop. Drones are expected to stop their role and remain in safe hold. The Worker freezes in place on an emergency stop or Queen-link loss rather than continuing to move home. Its saved route is preserved; after the link returns, verify that the turtle has not been moved and issue recover <computer_id> at the Queen to authorize retracing. resume clears the latch; drones re-register before launching their assigned roles again.

This is a software stop, not a server-level power cut. A computer that is physically destroyed, unloaded, out of Rednet range or out of power cannot receive a stop message. Use a world backup and keep access to the server console.

## Security

The GitHub repository is public and contains no pairing secret.

- The Queen installer asks you to create a private pairing key of at least 32 non-space characters.
- The key is stored locally as hive_secret.txt on the Queen and each drone.
- The same key is entered during each drone's first installation.
- Messages are signed with HMAC-SHA256 and timestamped/sequence-checked.
- The key is never included in the Rednet packet; message contents are still visible to someone listening to Rednet.
- The key is not a substitute for server permissions, trusted operators or a private server.

Never commit hive_secret.txt, hive_memory.txt, backups or other local state files to GitHub. If a key is exposed, rerun the Queen and every drone installer with a new matching key.

## Installation

See SERVER_DEPLOYMENT.md for the step-by-step HIVE installation. See MOD_INSTALLATION.md for the optional-but-recommended NeoForge spreading-block companion mod.

Short version:

1. Back up the world.
2. Install a modem on the Queen and a wireless modem upgrade on each turtle.
3. Attach a Player Detector to the Queen's wired peripheral network if you want owner/hostile-player detection.
4. Download installer.lua on the Queen, run installer queen, and create a private pairing key.
5. Download installer.lua on each turtle, run installer drone, and enter the same key.
6. Run doctor on every device.
7. Run queen on the Queen and drone on each turtle.
8. Register the protected owner with owner <username>.
9. Keep infection mode at BIOMASS until the controlled test plan passes.

startup.lua is installed on both types of device. After reboot, it starts queen.lua on a computer and drone.lua on a turtle.

## Repository files

- hive_config.lua – release, roles, infection allowlists, palette, timing and safety configuration.
- hive_crypto.lua – SHA-256, HMAC-SHA256, canonical serialization and persistent message sequence.
- hive_raid.lua – tested Queen RAID escalation state machine.
- companion-mod/ – NeoForge 1.21.1 mod source for HIVE Biomass and HIVE Core spreading blocks.
- MOD_INSTALLATION.md – companion mod build and installation guide.
- hive_common.lua – shared turtle API, Rednet authentication, inventory, conversion and safe control helpers.
- queen.lua – central coordinator and command console.
- drone.lua – turtle registration, role launch and emergency safe hold.
- worker.lua – spiral-sector patrol and infection conversion.
- builder.lua – dark relay node construction.
- supplier.lua – fuel relay.
- soldier.lua – hostile-player alert sentinel.
- doctor.lua – local installation/hardware diagnostics.
- installer.lua – downloads the correct files and provisions the local pairing key.
- startup.lua – HIVE auto-start launcher.
- gps_host.lua – persistent startup program for dedicated GPS host computers.
- tests/crypto_test.lua – SHA-256/HMAC known-vector checks.
- tests/common_test.lua – fuel, infection allowlist, vegetation and owner-clearance checks.
- tests/raid_test.lua – automatic RAID escalation and restoration checks.
- .github/workflows/lua-check.yml – Lua 5.2 syntax, crypto, shared-library and RAID-state CI.
- SERVER_DEPLOYMENT.md – server deployment instructions.
- TEST_PLAN.md – required staged test plan.

## Development status

This project is maintained as a staged release. The companion mod now adds a limited, player-buffered natural spreading block. Physical player combat, automated mining/crafting, turtle reproduction, chunk-aware territory mapping and large-scale autonomous construction remain unimplemented.
