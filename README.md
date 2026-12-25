# HIVE

Autonomous CC:Tweaked turtle swarm for Minecraft 1.21.1.

## Current release

**Phase 2 – Colony seed (v0.2)**

This release adds automatic role assignment, persistent Queen memory, a bounded Spore-cleanup Worker, a starter shelter Builder, and a stationary fuel Supplier.

It is a controlled colony prototype, not yet an unlimited world-consuming system. It does not attack mobs, use player detection, mine ordinary terrain, or automatically generate fuel.

## Files

- queen.lua — central controller and persistent drone registry.
- drone.lua — turtle registration and role launcher.
- hive_config.lua — role order, safety allowlists, and operating limits.
- hive_common.lua — shared networking, fuel, inventory, and safe block functions.
- worker.lua — bounded 6-by-4 Spore/mycelium/sculk cleanup patrol with return-to-base.
- builder.lua — builds a small three-sided shelter with a roof.
- supplier.lua — moves fuel from a source chest to an output chest without moving.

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

The whitelist includes common Spore biomass and infested block IDs, rooted mycelium, rotten wood variants, vanilla mycelium, sculk, and sculk vein. The public Spore wiki lists these blocks; exact registry IDs can vary if a mod update changes them.

The Worker sweeps a bounded 6-by-4 area and retraces its recorded path. It requires sufficient fuel before leaving. It does not dig the floor.

The Builder uses only the approved block list in hive_config.lua. It checks the build site before placing blocks. It builds one small three-sided shelter with a roof and an open entrance.

The Supplier is stationary. It transfers only coal, charcoal, coal blocks, and blaze rods from a front input chest to a rear output chest.

## Worker docking layout

Place the Worker at its home position facing the work area:

- Fuel chest directly behind the Worker. It must contain only coal, charcoal, coal blocks, or blaze rods.
- Material chest directly to the Worker's left. It receives collected materials.
- Keep the 6-by-4 work sector flat, open, and away from cliffs, lava, water, and valuable builds.
- The Worker checks that a chest is present before sucking fuel or dropping collected materials.

The Worker can refill from its own inventory or its rear fuel chest. The fuel still needs to be stocked in that chest; automated coal mining and fuel production are planned for a later phase.

## Supplier layout

The Supplier stands between two containers:

- Fuel input chest directly in front.
- Fuel output chest directly behind.
- Put only fuel items in the input chest.

The Supplier does not move and does not consume fuel.

## Builder setup

- Place the Builder at an open, flat build site.
- Give it at least 8 blocks matching the approved build list in hive_config.lua.
- The current starter shelter is small: three lower walls, four upper walls, and a roof block.
- It needs open space around the turtle and above it.

## Install / update

CC:Tweaked HTTP must be enabled and raw.githubusercontent.com allowed in the server configuration.

### Queen computer

Download these files:

- wget https://raw.githubusercontent.com/Gonduner/HIVE/main/hive_config.lua hive_config.lua
- wget https://raw.githubusercontent.com/Gonduner/HIVE/main/queen.lua queen.lua

Then run: queen

### Every turtle

Download these files:

- wget https://raw.githubusercontent.com/Gonduner/HIVE/main/hive_config.lua hive_config.lua
- wget https://raw.githubusercontent.com/Gonduner/HIVE/main/hive_common.lua hive_common.lua
- wget https://raw.githubusercontent.com/Gonduner/HIVE/main/drone.lua drone.lua

Also download the role program(s) that the Queen may assign:

- wget https://raw.githubusercontent.com/Gonduner/HIVE/main/worker.lua worker.lua
- wget https://raw.githubusercontent.com/Gonduner/HIVE/main/builder.lua builder.lua
- wget https://raw.githubusercontent.com/Gonduner/HIVE/main/supplier.lua supplier.lua

Then run: drone

Stop the old scripts with Ctrl+T before updating them. Update the Queen and all turtles to the same release; Phase 2 version 2 devices do not communicate with Phase 1 version 1 scripts.

## Test order

1. Update Queen and the first turtle.
2. Confirm the Queen assigns the first turtle WORKER.
3. Put fuel in the rear chest and materials chest on the left.
4. Start the Worker in a flat, disposable test area.
5. Confirm it returns to base and reports its purged block count.
6. Add a second wireless turtle to test BUILDER.
7. Add a third wireless turtle to test SUPPLIER.

## Not included yet

- Long-range coordinate/GPS navigation and map memory.
- Unlimited frontier expansion across chunks.
- Automated coal/charcoal production.
- Supplier delivery directly to moving Workers.
- Soldier combat and Advanced Peripherals player detection.
- Automatic structure selection and large procedural megastructures.
- Spore mob combat, entity detection, and threat classification.

These will be added after the bounded colony loop is verified in the target modpack.
