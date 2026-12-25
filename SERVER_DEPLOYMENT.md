# HIVE 3.0.0-rc1 – Server deployment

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

## 2. Peripheral and base layout

### Queen

- Place the Queen computer in a protected base room.
- Attach/open a wireless modem.
- Connect the Player Detector to the Queen over a wired modem/cable network, or place it where the Queen can discover it as a peripheral.
- Keep the Queen in a loaded chunk. The Queen cannot manage drones while it is unloaded.

### Worker docking station

Orient the Worker so it faces out toward its work area:

- Material/output chest: directly to the Worker's left.
- Fuel chest: directly behind the Worker.
- Keep the front path open.
- Stock the Worker with black concrete/blackstone/polished blackstone bricks for infection replacement.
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

Place Builder at a clear, flat construction site with room at the front, back, left, right and above. Put at least seven blocks from the approved dark build palette in its inventory.

### Soldier

The Soldier is currently a stationary Sentinel. Place it in a safe, loaded position with Rednet range to the Queen. An optional speaker can be attached for an audible alert. It does not physically attack players in this release.

## 3. CC:Tweaked HTTP setup

The installer downloads scripts from GitHub using the CC:Tweaked HTTP API.

On the server/world configuration, ensure HTTP is enabled and that raw.githubusercontent.com is permitted by the HTTP allowlist. Do not enable unrestricted access to every host unless that is an intentional server decision. Restart the world/server after changing the CC:Tweaked server configuration.

## 4. Install the Queen

On the Queen computer terminal:

    wget https://raw.githubusercontent.com/Gonduner/HIVE/main/installer.lua installer.lua
    installer queen

The installer downloads the Queen package and prompts you to create a private pairing key with at least 32 non-space characters. Use a unique random-looking string; do not reuse an account password.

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

## 7. Queen operating commands

    help
    status
    players
    owner <username>
    owner clear
    mode biomass
    mode world confirm
    mode off
    role <computer_id> WORKER
    role <computer_id> BUILDER
    role <computer_id> SUPPLIER
    role <computer_id> SOLDIER
    shutdown
    resume

Start with mode biomass. mode world confirm is destructive and should only be used in a backup/test world. shutdown latches the stop; resume explicitly clears it.

## 8. Worker resource requirements

A Worker needs:

- Fuel already in its inventory or the rear fuel chest.
- Black HIVE palette blocks in its inventory to convert infection targets.
- A suitable mining tool.
- A directly adjacent output chest on the left.
- A directly adjacent fuel chest behind.

The sector patrol starts at 6x4 positions. It uses a persistent spiral sector index and a bounded local radius. This is local relative navigation, not GPS. It requires a clear/known route; unknown solid obstacles are not dug.

## 9. Backups and recovery

Before changing HIVE versions:

- Stop the Queen and all running role programs with Ctrl+T.
- Back up the Minecraft world.
- Keep copies of hive_memory.txt, hive_secret.txt, worker_stats.txt and turtle inventory contents somewhere private/safe.
- Do not overwrite or lose the Queen's hive_secret.txt; all turtles must use the same key.
- Install matching files on all devices. HIVE devices using different release/protocol versions will ignore each other.

If the key is lost, create a new key by reinstalling the Queen package and then reinstall every turtle with that new key.

If a turtle gets stuck, stop its program with Ctrl+T, recover it manually and inspect the obstruction. Do not assume its recorded route can recover from lava, water, explosions, moving structures or chunk unloads.

## 10. Auto-start

The installer downloads startup.lua. After installation, rebooting a Queen computer starts queen.lua; rebooting a turtle starts drone.lua.

Test this after the first successful manual start. If you have an older startup.lua, rerun the installer on each device.
