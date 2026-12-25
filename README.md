# HIVE

Autonomous CC:Tweaked turtle swarm for Minecraft 1.21.1.

## Current release

**Phase 2.1 – Faster Worker and vegetation clearing**

This update improves the Worker with low-vegetation clearing, faster patrol timing, visible progress, and inventory-aware docking. It retains automatic role assignment, persistent Queen memory, the Builder, and the stationary fuel Supplier.

This is a controlled colony prototype, not yet an unlimited world-consuming system. It does not attack mobs, use player detection, mine ordinary terrain, or automatically generate fuel.

## Files

- queen.lua — central controller and persistent drone registry.
- drone.lua — turtle registration and role launcher.
- hive_config.lua — role order, safety allowlists, and operating limits.
- hive_common.lua — shared networking, fuel, inventory, and safe block functions.
- worker.lua — growing bounded Spore/mycelium/sculk cleanup patrol with return-to-base.
- builder.lua — builds a small three-sided shelter with a roof.
- supplier.lua — moves fuel from a source chest to an output chest without moving.
- installer.lua — downloads the correct files for a Queen or drone.

## Role assignment

New drones are assigned in this order:

1. WORKER
2. BUILDER
3. SUPPLIER
4. WORKER
5. WORKER
6. BUILDER
7. SUPPLIER
8. WORKER

The Queen remembers drone IDs and roles in hive_memory.txt. Rebooting the Queen does not erase the registry.

## Important safety rules

The Worker only digs exact block IDs listed in hive_config.lua. It does not dig unknown blocks, ordinary stone, ores, chests, spawners, Organite, or human remains. If an unknown block blocks its route, it stops the sweep and attempts to return home.

The whitelist includes common Spore biomass and infested block IDs, rooted mycelium, rotten wood variants, vanilla mycelium, sculk, and sculk vein. The public Spore wiki lists these block families and IDs. A future mod update or a datapack can change a registry name; test in a disposable area first.

The Worker sweeps an initial 6-by-4 area, then grows the next patrol area by two blocks in each dimension after a completed sweep, up to 32-by-32. It retraces its recorded path.

The Worker now has a second allowlist for low vegetation that blocks its route. It includes Regions Unexplored short sandy grass (regions_unexplored:sandy_grass), steppe grass, medium grass, ashen grass, frozen grass, windswept grass, bladed grass, grass sprouts, and mycotoxic grass, plus vanilla short grass, fern, and dead bush. These plants are cleared as ordinary obstacles and are not counted as Spore biomass. Other unknown blocks, trees, leaves, tall plants, and shrubs remain protected.

The Worker shows its current patrol row/cell, fuel, and salvage-slot count on its terminal. The wait between patrol cycles is 3 seconds, and the post-dig delay is 0.05 seconds. Actual turtle movement still takes Minecraft ticks.

The Worker docks and unloads after each sweep, and also returns early when it has 10 salvage-occupied slots. Its output chest must touch the turtle directly on the left. Fuel, clean floor-replacement blocks, and tools (pickaxes, axes, shovels, hoes, swords, shears, brushes, and wrenches) are kept rather than dumped into the output chest.


When a whitelisted infected block is directly below the Worker, it is replaced immediately with a clean block from the Worker's floor-material reserve. Carry a stack of approved clean floor blocks (such as deepslate or blackstone) before starting. If the Worker has no clean replacement block, it will not dig the floor.

The Worker does not dig unknown blocks, ordinary terrain, ores, containers, spawners, Organite, human remains, or unlisted foliage. If an unapproved block blocks its route, it stops and returns.

The Builder uses only the approved block list in hive_config.lua. It checks its build site before placing blocks. It builds one small shelter with three lower walls, three upper walls, a roof, and a two-block-high open entrance.

The Supplier is stationary. It transfers only coal, charcoal, coal blocks, and blaze rods from a front input chest to a rear output chest.

## Worker / Supplier docking layout

Arrange the fuel relay in a straight line. The Supplier faces north:

- Fuel INPUT chest directly in front of the Supplier (north).
- Supplier turtle in the middle, facing north.
- Fuel OUTPUT chest directly behind the Supplier (south).
- Worker turtle immediately south of the output chest, facing south into its work area. The output chest is directly behind the Worker.
- Place the Worker's MATERIAL chest on its left (east, when it faces south).

The fuel input chest must contain only coal, charcoal, coal blocks, or blaze rods. The Supplier automatically transfers those fuels to the output chest. The Worker takes fuel from the output chest when docked.

The fuel still needs to be put into the input chest. Automated coal/charcoal production is planned for a later phase.

The Worker checks that a standard chest, trapped chest, or barrel is present before sucking fuel or depositing materials. For the first test, use vanilla chests or barrels.

## Builder setup

- Place the Builder at an open, flat build site.
- Load at least 7 blocks matching the approved build list in hive_config.lua.
- Keep the front, left, back, and right sides clear at ground level and upper level.
- Keep the space above the turtle clear.
- The Builder makes one starter shelter and then remains on standby.

## Install / update

CC:Tweaked HTTP must be enabled and raw.githubusercontent.com allowed in the server configuration.

First, download the installer on each computer:

    wget https://raw.githubusercontent.com/Gonduner/HIVE/main/installer.lua installer.lua

### Queen computer

Run:

    installer queen

Then run:

    queen

### Every turtle

Run:

    installer drone

Then run:

    drone

Stop the old Phase 1 scripts with Ctrl+T before updating them. Update the Queen and all turtles to the same release; Phase 2 version 2 devices do not communicate with Phase 1 version 1 scripts.

## Test order

1. Press Ctrl+T on the running Queen and Worker programs.
2. Download or update installer.lua on the Queen and first turtle.
3. Run installer queen on the Queen.
4. Run installer drone on the first turtle.
5. Restart the Queen, then run drone on the first turtle.
6. Confirm the Queen assigns the first turtle WORKER.
7. Give the Worker a fuel supply chest behind it, a material chest to its left, and a stack of clean replacement floor blocks in its inventory.
8. Test the Worker in a flat, disposable 6-by-4 area before allowing it to expand. Stop it with Ctrl+T after its first return if you only want the initial test.
9. Stock the Supplier's input chest with coal and place a Supplier turtle between the input/output chests to automate the fuel relay.
10. Add a second wireless turtle and load it with 7 approved building blocks to test BUILDER.
11. Add a third turtle to test SUPPLIER.

## Not included yet

- GPS/world-coordinate mapping and multi-sector navigation.
- Unlimited frontier expansion across chunks or dimensions.
- Automated coal/charcoal production and resource mining.
- Supplier delivery of building materials to Builders.
- Soldier combat and Advanced Peripherals player detection.
- Large procedural megastructures and threat classification.
- Automated food, tool, and repair logistics.

These will be added after the bounded colony loop is verified in the target modpack.
