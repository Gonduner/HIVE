# HIVE

Autonomous CC: Tweaked turtle swarm for Minecraft 1.21.1.

HIVE is being developed for the user's Minecraft 1.21.1 NeoForge modpack. The project uses CC:Tweaked for turtle automation and Rednet for coordination.

## Current development status

**Phase 1 – Queen/drone network test**

This first release only tests wireless networking, registration, and heartbeat monitoring. It does not move, dig, build, attack, or change the world.

### Files

- \`queen.lua\` – runs on the central computer. It listens for drones, registers them, acknowledges heartbeats, and marks silent drones offline.
- \`drone.lua\` – runs on a wireless mining turtle. It announces itself, receives the Queen's acknowledgement, and reports its fuel level every five seconds.

## Requirements

- CC:Tweaked installed and working.
- One computer for the Queen (an Advanced Computer is recommended but not required).
- A wireless modem attached to the Queen computer.
- One turtle with a wireless modem upgrade installed.
- Keep the Queen and test turtle close together for the first test.
- Both devices must be in the same dimension for this basic wireless test.

The wireless modem is a turtle upgrade; do not attach a second modem as an ordinary block to the turtle.

## Install from GitHub

The files are hosted on the \`main\` branch. Run the following one-line command on the relevant computer.

### Queen computer

Download:

\`\`\`text
wget https://raw.githubusercontent.com/Gonduner/HIVE/main/queen.lua queen.lua
\`\`\`

Start:

\`\`\`text
queen
\`\`\`

### Wireless mining turtle

Download:

\`\`\`text
wget https://raw.githubusercontent.com/Gonduner/HIVE/main/drone.lua drone.lua
\`\`\`

Start:

\`\`\`text
drone
\`\`\`

## Expected result

The Queen terminal should show:

- Network: ONLINE
- Registered drones: 1
- The turtle's computer ID and label
- Status: ONLINE
- Its current fuel level

The turtle should show that it has connected to the Queen and display its assigned status as \`UNASSIGNED\`.

The Queen marks a drone offline if no heartbeat is received for 20 seconds. The turtle retries discovery if the Queen stops responding.

## Stopping the test

Press \`Ctrl+T\` in the relevant computer terminal to stop the running program. This phase performs no turtle movement or block interaction.

## HTTP download access

CC:Tweaked's \`wget\` program uses its HTTP API. If downloads are blocked, check the world's CC:Tweaked server configuration:

\`serverconfig/computercraft-server.toml\`

The HTTP rules must allow requests to \`raw.githubusercontent.com\`. Do not broadly allow every host unless you intentionally want that security trade-off. Restart the world/server after changing the configuration.

## Planned next phases

1. Reliable Queen/drone networking and registration.
2. Role assignment and shared HIVE library.
3. Worker exploration, floor placement, and biomass inspection.
4. Builder structures.
5. Soldier patrol and alert response.
6. Supplier and fuel logistics.
7. Persistent memory, coordination, and controlled replication.

Features will be added only after the current phase has been tested in the target modpack.
