-- HIVE QUEEN
-- Phase 1: Rednet discovery, registration, and heartbeat monitoring
-- Target: CC:Tweaked / CraftOS 1.9
-- This phase is monitor-only. It does not assign work or move drones.

local PROTOCOL = "HIVE_ORGANISM_V3"
local VERSION = 1
local HEARTBEAT_TIMEOUT = 20

local queenId = os.getComputerID()
local drones = {}

os.setComputerLabel("HIVE_QUEEN")

-- Open every attached modem for Rednet.
peripheral.find("modem", rednet.open)

if not rednet.isOpen() then
    printError("HIVE: No modem is open.")
    print("Attach a wireless modem, then run queen again.")
    return
end

rednet.host(PROTOCOL, "HIVE_QUEEN")

local function countDrones()
    local count = 0
    for _ in pairs(drones) do
        count = count + 1
    end
    return count
end

local function registerOrUpdate(sender, message)
    local drone = drones[sender]
    local isNew = false

    if not drone then
        drone = {
            label = "DRONE_" .. tostring(sender),
            device = "UNKNOWN",
            role = "UNASSIGNED",
            fuel = "?",
            lastSeen = os.clock(),
            online = true
        }
        drones[sender] = drone
        isNew = true
    end

    if type(message.label) == "string" then
        drone.label = string.sub(message.label, 1, 24)
    end

    if type(message.device) == "string" then
        drone.device = string.sub(message.device, 1, 16)
    end

    if type(message.fuel) == "number" or message.fuel == "unlimited" then
        drone.fuel = message.fuel
    end

    drone.lastSeen = os.clock()
    drone.online = true

    return drone, isNew
end

local function sendWelcome(target, drone)
    rednet.send(target, {
        type = "WELCOME",
        version = VERSION,
        queenId = queenId,
        role = drone.role
    }, PROTOCOL)
end

local function sendAck(target, drone)
    rednet.send(target, {
        type = "ACK",
        version = VERSION,
        queenId = queenId,
        role = drone.role
    }, PROTOCOL)
end

local function render()
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()
    term.setCursorPos(1, 1)

    print("========== HIVE QUEEN ==========")
    print("Computer ID: " .. tostring(queenId))
    print("Network: ONLINE")
    print("Protocol: " .. PROTOCOL)
    print("Registered drones: " .. tostring(countDrones()))
    print("--------------------------------")

    local ids = {}
    for id in pairs(drones) do
        ids[#ids + 1] = id
    end
    table.sort(ids)

    if #ids == 0 then
        print("No drones registered.")
    end

    for _, id in ipairs(ids) do
        local drone = drones[id]
        local status = drone.online and "ONLINE" or "OFFLINE"
        local age = math.max(0, math.floor(os.clock() - drone.lastSeen))

        print("#" .. tostring(id) .. " " .. drone.label)
        print("  Type: " .. drone.device .. " | " .. status)
        print("  Role: " .. drone.role)
        print("  Fuel: " .. tostring(drone.fuel))
        print("  Last signal: " .. tostring(age) .. "s ago")
    end

    print("--------------------------------")
    print("Monitoring active. Ctrl+T to stop.")
end

render()

while true do
    local sender, message = rednet.receive(PROTOCOL, 1)
    local changed = false

    if sender and type(message) == "table" and message.version == VERSION then
        if message.type == "JOIN" then
            local drone = registerOrUpdate(sender, message)
            sendWelcome(sender, drone)
            changed = true

        elseif message.type == "HEARTBEAT" then
            local drone, isNew = registerOrUpdate(sender, message)

            if isNew then
                sendWelcome(sender, drone)
            else
                sendAck(sender, drone)
            end

            changed = true

        elseif message.type == "GOODBYE" then
            local drone = drones[sender]
            if drone then
                drone.online = false
                drone.lastSeen = os.clock()
                changed = true
            end
        end
    end

    local now = os.clock()

    for _, drone in pairs(drones) do
        if drone.online and now - drone.lastSeen > HEARTBEAT_TIMEOUT then
            drone.online = false
            changed = true
        end
    end

    if changed then
        render()
    end
end
