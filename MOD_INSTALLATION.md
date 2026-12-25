# HIVE Infection companion mod – installation

The companion mod adds the actual HIVE world blocks. The CC:Tweaked scripts can still run without it, but they will fall back to vanilla black blocks and will not have natural HIVE growth.

## What it adds

- `hive:hive_biomass`: ordinary HIVE growth. On a successful random tick it attempts to replace one adjacent allowlisted block.
- `hive:hive_core`: a tougher, brighter growth anchor. On a successful random tick it can replace up to two adjacent allowlisted blocks.
- Both blocks project a hostile-mob corruption field on random ticks. Biomass deals 1 magic damage and applies Wither briefly within 2 blocks. Core deals 2 magic damage and applies Wither within 4 blocks. The effect targets hostile Monster entities, not players.

Growth uses Minecraft random ticks, so it only occurs in loaded chunks and is affected by the world's random tick speed. It does not force-load chunks.

The allowlist includes selected dirt/sand/gravel/clay-like blocks, mycelium/sculk and selected Spore biomass. It never replaces block entities, fluids, ores, chests, machines or unknown blocks.

**Player buffer:** growth checks both its source and destination and pauses within 24 blocks of every online player. This is deliberately stricter than the single-owner rule used by turtle navigation. It reduces unwanted growth around bases but cannot guarantee protection from lag or a player entering an already infected area.

## Build download

The repository builds the mod automatically through GitHub Actions.

1. Open the [HIVE Actions page](https://github.com/Gonduner/HIVE/actions).
2. Open the newest successful **HIVE companion mod build** run.
3. Download the artifact named **HIVE-Infection-NeoForge-1.21.1**.
4. Extract the ZIP; it contains the mod JAR.

The mod is built with Java 21, NeoForge 21.1.268 and Minecraft 1.21.1. The mod metadata declares NeoForge 21.1.268 or newer. Check your modpack's exact NeoForge version before installing.

## Install on the server and clients

1. Stop the Minecraft server.
2. Put the JAR in the server's `mods` folder.
3. Put the same JAR in the `mods` folder of every client that joins.
4. Start the server and clients with the same modpack version.

If the JAR is absent on a client, it may not understand HIVE block registry entries and will not be able to join reliably. The server and all clients must use the same build.

The mod does not need to be installed on the CC:Tweaked computers or turtles; it is a normal Minecraft mod.

## Give the colony living blocks

After installing the JAR, rerun the Queen and turtle installers so their Lua configuration knows the new registry IDs:

On the Queen computer:

```text
wget https://raw.githubusercontent.com/Gonduner/HIVE/main/installer.lua installer.lua
installer queen
```

On every turtle:

```text
wget https://raw.githubusercontent.com/Gonduner/HIVE/main/installer.lua installer.lua
installer drone
```

The installer preserves the local pairing key. Do not create a new key during an update.

Load each Worker with a stack of **HIVE Biomass** if available. The Worker prefers that item for replacing targets, with black concrete, blackstone and polished blackstone bricks as fallbacks. Load the Builder with HIVE Cores if you want its relay structure to act as a growth anchor.

## Connect the Queen emergency stop to natural growth

The companion mod adds a HIVE Emergency Control Port. It listens for redstone power:

- Powered = natural HIVE growth paused.
- Unpowered = natural HIVE growth allowed.

The Queen uses its redstone output on the `bottom` side by default. Place the Queen computer directly above a HIVE Emergency Control Port, or run redstone from the selected Queen side to the port. The configured side is `C.emergency_control_side` in `hive_config.lua`.

After this is wired:

- `shutdown` on the Queen latches the stop, saves it, and powers the Control Port.
- `resume` clears the latch and removes power from the Control Port.
- When the Queen reboots, it restores the redstone output from the saved emergency latch.

The port must remain in a loaded chunk. If it is not installed or wired, the Queen still stops the turtle roles, but autonomous block growth continues independently. Use the operator command `/hive growth pause` as a manual fallback in that case.

Server operators can also use these companion-mod commands as a manual fallback:

```text
/hive growth status
/hive growth pause
/hive growth resume
```

The manual pause is in-memory and resets on a server restart. The Queen-controlled redstone latch is the preferred emergency-stop integration.

## Safe first test

Use a backup or disposable creative world first:

- Place one HIVE Biomass block beside dirt and one beside a known Spore biomass block.
- Keep all players at least 30 blocks away while observing growth.
- Confirm it spreads only to known allowlisted blocks.
- Place a chest, machine, ore and an unknown mod block beside a growth block; confirm none are replaced.
- Walk within 24 blocks and confirm new growth stops.
- Place a HIVE Core in a separate test patch and compare its growth rate with ordinary biomass.
- Put a hostile monster near Biomass and Core separately; confirm their different damage/Wither ranges.
- Put a player near infected blocks; confirm the aura never damages the player.
- Pause growth with /hive growth pause or the Queen emergency port; confirm both spread and hostile-mob corruption stop.

Do not enable `raid arm` or `mode overdrive confirm` in a valuable survival world until these tests and the normal HIVE safety tests pass.
