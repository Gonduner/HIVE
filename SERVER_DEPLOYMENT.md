# HIVE 3.0.0-rc3 – Server deployment

This document is for deploying HIVE into the Minecraft 1.21.1 NeoForge/CC:Tweaked instance. Use a world backup and a disposable test area first.

## 1. Required devices

Minimum network test:

- One CC:Tweaked computer for the Queen.
- One turtle with a wireless modem upgrade for the Worker.
- A modem attached to the Queen computer.
- A wireless Rednet connection between them.

Recommended first colony:

- One Queen computer.
- One Worker turtle.
- One Builder turtle.
- One Supplier turtle.
- One Soldier/Sentinel turtle.
- One Advanced Peripherals Player Detector attached to the Queen's wired peripheral network.
- A chunk loader for the Queen/base area, if your server intends the base to remain active while players are away.

A mining turtle upgrade with a pickaxe is recommended for the Worker. It must have a suitable tool to dig blocks in the modpack.

For natural HIVE growth, install the companion NeoForge mod on the server and every client before starting the colony. Follow MOD_INSTALLATION.md. The mod is built for Minecraft 1.21.1 / NeoForge 21.1.268+ and registers hive:hive_biomass and hive:hive_core.

## 2. Peripheral and base layout

### Queen

- Place the Queen computer in a protected base room.
- Attach/open a wireless modem.
- Connect the Player Detector to the Queen over a wired modem/cable network, or place it where the Queen can discover it as a peripheral.
- Keep the Queen in a loaded chunk. The Queen cannot manage drones while it is unloaded.
- With the companion mod installed, place a HIVE Emergency Control Port directly below the Queen computer. The default `C.emergency_control_side` is `bottom`. This lets `shutdown` and `resume` also pause and resume natural HIVE block growth. See MOD_INSTALLATION.md.

### Worker docking station

Orient the Worker so it faces out toward its work area:

- Material/output chest: directly to the Worker's left.
- Fuel chest: directly behind the Worker.
- Keep the front path open.
- Preferably stock the Worker with hive:hive_biomass for infection replacement. Vanilla black concrete/blackstone/polished blackstone bricks remain fallbacks.
- Keep clean palette blocks in reserve; the Worker does not consume those for fuel or deposit them as salvage.

The Worker deposits salvage and refuels only when it has returned to the starting position. A missing/full output chest is reported.

### Supplier

The Supplier is stationary and faces its input chest:

- Fuel INPUT chest directly in front.
- Supplier turtle in the middle.
- Fuel OUTPUT chest directly behind.
- Input chest must contain only approved fuel items: coal, charcoal, coal blocks or blaze rods.

The Worker fuel chest is separate; position it at the Worker's docking station and manually restock it or connect the Supplier output into the station's supply chain. The current Supplier does not transport fuel to a remote Worker.

### Builder

Place Builder at a clear, flat construction site with room at the front, back, left, right and above. Put at least seven blocks from the approved dark build palette in its inventory. It also requires a registered protected owner and a fresh Player Detector scan; it holds if proximity cannot be verified. If the companion mod is installed, load hive:hive_core first; those cores become faster-growing HIVE expansion anchors.

### Soldier

The Soldier is currently a stationary Sentinel. Place it in a safe, loaded position with Rednet range to the Queen. An optional speaker can be attached for an audible alert. It does not physically attack players in this release.

## 3. CC:Tweaked HTTP setup

The installer downloads scripts from GitHub using the CC:Tweaked HTTP API.

On the server/world configuration, ensure HTTP is enabled and that raw.githubusercontent.com is permitted by the HTTP allowlist. Do not enable unrestricted access to every host unless that is an intentional server decision. Restart the world/server after changing the CC:Tweaked server configuration.

## 4. Install the Queen

On the Queen computer terminal:

    wget https://raw.githubusercontent.com/Gonduner/HIVE/main/installer.lua installer.lua
    installer queen

The installer downloads the Queen package, including `hive_raid.lua`, and prompts you to create a private pairing key with at least 32 non-space characters. Use a unique random-looking string; do not reuse an account password.

The installer stores the key locally in hive_secret.txt and displays it so you can enter the exact same key on every drone. Keep the key private. Do not put it in GitHub or screenshots.

Then run:

    doctor
    queen

The Queen command prompt appears as HIVE>.

## 5. Install each turtle

On each turtle:

    wget https://raw.githubusercontent.com/Gonduner/HIVE/main/installer.lua installer.lua
    installer drone

On the first installation, enter the exact pairing key displayed by the Queen installer. The installer stores it in the turtle's local hive_secret.txt.

Then run:

    doctor
    drone

The Queen assigns a role. A turtle that already has a valid local key keeps it when installer drone is run again.

## 6. Register the protected player

Make sure the owner is online and visible to the Player Detector. On the Queen terminal, enter:

    owner YOUR_MINECRAFT_USERNAME
    players

Check that the listed UUID matches your player. The stored UUID, not just the username, is used for the protected-owner comparison.

If the Player Detector is not found, doctor warns and the Queen reports NO_PLAYER_DETECTOR. Do not assume hostile-player detection is active until players shows the expected records.

### Multidimensional player detection

Advanced Peripherals documents multidimensional detection as requiring playerDetMultiDimensional=true and playerDetMaxRange=-1. Verify those exact settings in the config for the installed 0.8.2a build if the Queen must see players outside the detector's local range/dimension.

## 6A. GPS network for owner proximity protection

The Worker uses CC:Tweaked GPS to compare its position with the protected owner's Player Detector coordinates. If the owner is online in the Worker's configured dimension, the Worker will not move or convert blocks within the 48-block exclusion radius. It also waits if the detector scan is stale or no GPS fix is available.

Set up four GPS host computers in each dimension where Workers will operate:

1. Place four CC:Tweaked computers, each with a modem (wireless or compatible wired network).
2. Keep the four host computers and the Queen/Worker area loaded while HIVE is operating.
3. Put the GPS hosts in a three-dimensional constellation. Do not place all four in the same flat plane. Use a spread-out tetrahedron around/above the colony, within modem communication range.
4. Read the Minecraft block coordinates of each GPS computer.
5. On each dedicated GPS computer, install the persistent host startup program:

       wget https://raw.githubusercontent.com/Gonduner/HIVE/main/gps_host.lua startup.lua
       reboot

   On first boot it asks for that computer's own X, Y and Z block coordinates, saves them locally, and starts the built-in GPS host service. On later reboots it starts the service automatically. Do not use this GPS-host startup file on the Queen or a turtle; it replaces that computer's normal startup program.

6. Keep each GPS host running and loaded. A GPS host computer is occupied by its GPS service while it is running.
7. At the Worker, run:

       gps locate 2 false

   It should return three coordinates. If it returns nil or times out, check modem range, host geometry, dimension and chunk loading.

   It should return three coordinates. If it returns nil or times out, check modem range, host geometry, dimension and chunk loading.

Use the CC:Tweaked GPS guide for the placement diagram and troubleshooting. The GPS constellation must be in the same dimension as the Worker because GPS coordinates are dimension-local.

### Configure the Worker's dimension and radius

In hive_config.lua, C.owner_safety.dimension must match the dimension in which that Worker operates:

- Overworld: minecraft:overworld
- Nether: minecraft:the_nether
- End: minecraft:the_end

The default exclusion radius is 48 blocks. Increase C.owner_safety.radius for a larger buffer. If the protected owner is online in a different dimension, Advanced Peripherals must be configured for multidimensional scanning so the Queen receives the correct dimension and position. The Worker only needs a GPS constellation for its own dimension.

**Fail-closed behaviour:** if the owner has not been registered, Player Detector reports an error, the scan is older than 5 seconds, the owner coordinates/dimension are missing, or GPS cannot locate the Worker while the owner is in the Worker's dimension, the Worker waits in place. This is intentional; do not disable owner safety on a multiplayer server just to make a Worker move.

## 7. Queen operating commands

    help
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

Start with mode biomass and keep RAID disarmed while testing. The companion HIVE Biomass/Core blocks spread naturally into their fixed allowlist whenever they are in loaded chunks; this growth is controlled by the companion mod, not by the Lua mode command. The Queen emergency latch pauses this natural growth only when the HIVE Emergency Control Port is installed below the Queen computer and wired to its configured redstone output. Otherwise also issue `/hive growth pause` from the server console during an emergency. mode world confirm and mode overdrive confirm control additional Worker conversion behaviour and should only be used in a backup/test world. raid arm automatically switches Workers to OVERDRIVE when the Player Detector confirms a non-owner UUID; the previous Worker mode is restored when no hostile players remain visible. raid disarm cancels this behaviour. shutdown latches the stop; resume explicitly clears it.

## 8. Worker resource requirements

A Worker needs:

- Fuel already in its inventory or the rear fuel chest.
- Black HIVE palette blocks in its inventory to convert infection targets.
- A suitable mining tool.
- A directly adjacent output chest on the left.
- A directly adjacent fuel chest behind.

The sector patrol starts at 6x4 positions. It uses a persistent spiral sector index and a bounded local radius. In OVERDRIVE it converts all six faces around each visited cell and expands the sector radius from 4 to 8. This is local relative navigation, not GPS. Before recovery, verify the Worker remains exactly where it stopped; then use recover <computer_id> at the Queen to authorize retracing its saved route. Never authorize recovery if the turtle was manually moved. It requires a clear/known route; unknown solid obstacles are not dug.

## 9. Backups and recovery

Before changing HIVE versions:

- Stop the Queen and all running role programs with Ctrl+T.
- Back up the Minecraft world.
- Keep copies of hive_memory.txt, hive_secret.txt, worker_stats.txt and turtle inventory contents somewhere private/safe.
- Do not overwrite or lose the Queen's hive_secret.txt; all turtles must use the same key.
- Install matching files on all devices. HIVE 3.0.0-rc3 uses protocol V4; older V3 devices will ignore it. Re-run `installer queen` on the Queen and `installer drone` on every turtle. The installer preserves existing local `hive_secret.txt` keys, so keep the same key on every device.
- Install the companion JAR on the Minecraft server and all clients separately. Updating the Lua programs does not install the Minecraft mod.

If the key is lost, create a new key by reinstalling the Queen package and then reinstall every turtle with that new key.

If a turtle gets stuck, stop its program with Ctrl+T, recover it manually and inspect the obstruction. Do not assume its recorded route can recover from lava, water, explosions, moving structures or chunk unloads.

## 10. Auto-start

The installer downloads startup.lua. After installation, rebooting a Queen computer starts queen.lua; rebooting a turtle starts drone.lua.

Test this after the first successful manual start. If you have an older startup.lua, rerun the installer on each device.
