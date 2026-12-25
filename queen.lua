-- HIVE QUEEN
-- Phase 2: Persistent drone registry and automatic role assignment.

local C = require("hive_config")
local MEMORY_FILE = "hive_memory.txt"

local queenId = os.getComputerID()
local state = {
    drones = {},
    totalPurged = 0,
    totalBuilds = 0,
    lastEvent = "QUEEN_BOOT"
}

os.setComputerLabel("HIVE_QUEEN")

if fs.exists(MEMORY_FILE) then
    local handle = fs.open(MEMORY_FILE, "r")
    if handle then
        local raw = handle.readAll()
        handle.close()
        local ok, saved = pcall(textutils.unserialize, raw)
        if ok and type(saved) == "table" then
            state = saved
            state.drones = state.drones or {}
            state.totalPurged = state.totalPurged or 0
            state.totalBuilds = state.totalBuilds or 0
        end
    end
end

-- A reboot does not mean every saved drone is still connected.
for _, drone in pairs(state.drones) do
    drone.online = false
end

local function saveState()
    local handle = fs.open(MEMORY_FILE, "w")
    if handle then
        handle.write(textutils.serialize(state))
        handle.close()
    end
end

peripheral.find("modem", rednet.open)

if not rednet.isOpen() then
    printError("HIVE: No modem is open.")
    print("Attach a wireless modem and restart the Queen.")
    return
end

rednet.host(C.protocol, "HIVE_QUEEN")

local function droneCount()
    local n = 0
    for _ in pairs(state.drones) do n = n + 1 end
    return n
end

local function countRole(role)
    local n = 0
    for _, drone in pairs(state.drones) do
        if drone.role == role then n = n + 1 end
    end
    return n
end

local function assignRole()
    local index = droneCount() + 1
    if index <= #C.role_sequence then
        return C.role_sequence[index]
    end
    return "WORKER"
end

local function sendWelcome(id, drone)
    rednet.send(id, {
        type = "WELCOME",
        version = C.version,
        queenId = queenId,
        role = drone.role
    }, C.protocol)
end

local function render()
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()
    term.setCursorPos(1, 1)

    print("========== HIVE QUEEN ==========")
    print("Computer ID: " .. tostring(queenId))
    print("Network: ONLINE")
    print("Protocol: " .. C.protocol .. " / v" .. tostring(C.version))
    print("Registered drones: " .. tostring(droneCount()))
    print("Purged blocks: " .. tostring(state.totalPurged))
    print("Structures built: " .. tostring(state.totalBuilds))
    print("--------------------------------")
    print("WORKER " .. countRole("WORKER") ..
        " | BUILDER " .. countRole("BUILDER"))
    print("SUPPLIER " .. countRole("SUPPLIER"))
    print("--------------------------------")

    local ids = {}
    for id in pairs(state.drones) do ids[#ids + 1] = id end
    table.sort(ids)

    if #ids == 0 then print("No drones registered.") end

    for _, id in ipairs(ids) do
        local drone = state.drones[id]
        local status = drone.online and "ONLINE" or "OFFLINE"
        local age = math.max(0, math.floor(os.clock() - (drone.lastSeen or 0)))

        print("#" .. tostring(id) .. " " .. tostring(drone.label))
        print("  " .. tostring(drone.role) .. " | " .. status)
        print("  Fuel: " .. tostring(drone.fuel or "?") ..
            " | Task: " .. tostring(drone.task or "IDLE"))
        print("  Signal: " .. tostring(age) .. "s ago")
    end

    print("--------------------------------")
    print("Last event: " .. tostring(state.lastEvent))
    print("Hive memory: SAVED")
    print("Monitoring active. Ctrl+T to stop.")
end

local function handleMessage(sender, message)
    if type(message) ~= "table" or message.version ~= C.version then
        return false
    end

    if message.type == "JOIN" then
        local drone = state.drones[sender]

        if not drone then
            drone = {
                label = "HIVE_DRONE_" .. tostring(sender),
                role = assignRole(),
                online = false,
                fuel = "?",
                task = "REGISTERING"
            }
            state.drones[sender] = drone
        end

        drone.online = true
        drone.lastSeen = os.clock()
        drone.label = type(message.label) == "string" and
            string.sub(message.label, 1, 24) or drone.label
        drone.device = message.device or "TURTLE"

        sendWelcome(sender, drone)
        state.lastEvent = "DRONE_JOINED_" .. tostring(sender)
        saveState()
        return true

    elseif message.type == "HEARTBEAT" then
        local drone = state.drones[sender]

        if not drone then
            drone = {
                label = "HIVE_DRONE_" .. tostring(sender),
                role = assignRole(),
                online = true
            }
            state.drones[sender] = drone
            sendWelcome(sender, drone)
        end

        drone.online = true
        drone.lastSeen = os.clock()
        if type(message.label) == "string" then
            drone.label = string.sub(message.label, 1, 24)
        end
        drone.fuel = message.fuel or drone.fuel or "?"
        drone.task = message.task or "IDLE"
        drone.device = message.device or "TURTLE"
        saveState()
        return true

    elseif message.type == "REPORT" then
        local drone = state.drones[sender]
        if not drone then return false end

        drone.lastSeen = os.clock()
        drone.online = true

        if message.event == "PURGED_BLOCK" then
            state.totalPurged = state.totalPurged + 1
            state.lastEvent = "PURGED " .. tostring(message.block)
        elseif message.event == "BUILD_COMPLETE" then
            state.totalBuilds = state.totalBuilds + 1
            state.lastEvent = "STRUCTURE BUILT BY " .. tostring(sender)
        elseif message.event then
            state.lastEvent = tostring(message.event)
        end

        saveState()
        return true

    elseif message.type == "GOODBYE" then
        local drone = state.drones[sender]
        if drone then
            drone.online = false
            drone.lastSeen = os.clock()
            state.lastEvent = "DRONE_STOPPED_" .. tostring(sender)
            saveState()
            return true
        end
    end

    return false
end

render()

while true do
    local sender, message = rednet.receive(C.protocol, 1)
    local changed = false

    if sender and handleMessage(sender, message) then
        changed = true
    end

    local now = os.clock()
    for _, drone in pairs(state.drones) do
        if drone.online and now - (drone.lastSeen or 0) > C.offline_timeout then
            drone.online = false
            changed = true
        end
    end

    if changed then
        saveState()
        render()
    end
end
