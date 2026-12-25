-- HIVE DRONE
-- Phase 1: Queen discovery, registration, and heartbeat reporting
-- Target: CC:Tweaked / CraftOS 1.9
-- This phase does not move, dig, build, or attack.

local PROTOCOL = "HIVE_ORGANISM_V3"
local VERSION = 1
local HEARTBEAT_INTERVAL = 5
local QUEEN_TIMEOUT = 20
local JOIN_INTERVAL = 5

if not turtle then
    printError("HIVE DRONE must run on a turtle.")
    return
end

local id = os.getComputerID()
local label = os.getComputerLabel()

if not label or label == "" then
    label = "HIVE_DRONE_" .. tostring(id)
    os.setComputerLabel(label)
end

-- A wireless modem must be installed as the turtle's upgrade.
peripheral.find("modem", rednet.open)

if not rednet.isOpen() then
    printError("HIVE: No wireless modem is open.")
    print("Install a wireless modem upgrade, then run drone again.")
    return
end

local queenId = nil
local role = "UNASSIGNED"
local lastQueenContact = 0
local nextJoin = 0
local nextHeartbeat = 0

local function getFuel()
    return turtle.getFuelLevel()
end

local function showStatus(message)
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()
    term.setCursorPos(1, 1)

    print("========== HIVE DRONE ==========")
    print("Label: " .. label)
    print("Computer ID: " .. tostring(id))
    print("Network: " .. (queenId and "CONNECTED" or "SEARCHING"))
    print("Queen ID: " .. (queenId and tostring(queenId) or "NONE"))
    print("Role: " .. role)
    print("Fuel: " .. tostring(getFuel()))
    print("--------------------------------")
    print(message or "Waiting for instructions.")
    print("Ctrl+T to stop.")
end

local function sendJoin()
    rednet.broadcast({
        type = "JOIN",
        version = VERSION,
        label = label,
        device = "TURTLE",
        fuel = getFuel()
    }, PROTOCOL)
end

local function sendHeartbeat()
    rednet.send(queenId, {
        type = "HEARTBEAT",
        version = VERSION,
        label = label,
        device = "TURTLE",
        fuel = getFuel(),
        role = role
    }, PROTOCOL)
end

showStatus("Searching for the Queen...")

while true do
    local now = os.clock()

    -- If the Queen stops responding, search for it again.
    if queenId and now - lastQueenContact > QUEEN_TIMEOUT then
        queenId = nil
        role = "UNASSIGNED"
        nextJoin = 0
        showStatus("Queen connection lost. Reconnecting...")
    end

    if not queenId and now >= nextJoin then
        sendJoin()
        nextJoin = now + JOIN_INTERVAL

    elseif queenId and now >= nextHeartbeat then
        sendHeartbeat()
        nextHeartbeat = now + HEARTBEAT_INTERVAL
    end

    local sender, message = rednet.receive(PROTOCOL, 1)

    if sender and type(message) == "table" and message.version == VERSION then
        if message.type == "WELCOME" and message.queenId == sender then
            queenId = sender
            role = message.role or "UNASSIGNED"
            lastQueenContact = os.clock()
            nextHeartbeat = 0
            showStatus("Connected to HIVE QUEEN.")

        elseif queenId == sender and message.type == "ACK" then
            lastQueenContact = os.clock()

            if type(message.role) == "string" then
                role = message.role
            end

        elseif queenId == sender and message.type == "ROLE_UPDATE" then
            lastQueenContact = os.clock()

            if type(message.role) == "string" then
                role = message.role
                showStatus("Queen assigned a new role.")
            end

        elseif queenId == sender and message.type == "HIVE_STOP" then
            rednet.send(queenId, {
                type = "GOODBYE",
                version = VERSION,
                label = label
            }, PROTOCOL)

            showStatus("Queen ordered this drone to stop.")
            break
        end
    end
end

print("HIVE drone stopped.")
