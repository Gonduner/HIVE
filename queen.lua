-- HIVE QUEEN
-- Release 3.0.0: persistent command centre, emergency latch, player whitelist and monitoring.
-- Player detection uses Advanced Peripherals 1.21.1 peripheral name "player_detector".

local C = require("hive_config")
local Crypto = require("hive_crypto")
local DATA_FILE = "hive_memory.txt"

local queenId = os.getComputerID()
os.setComputerLabel("HIVE_QUEEN")

local function loadNetworkKey()
    if not fs.exists("hive_secret.txt") then return nil end

    local handle = fs.open("hive_secret.txt", "r")
    if not handle then return nil end

    local key = handle.readAll()
    handle.close()

    key = string.gsub(key or "", "%s+", "")
    if #key < 32 then return nil end
    return key
end

local NETWORK_KEY = loadNetworkKey()

if not NETWORK_KEY then
    printError("HIVE: Missing or invalid hive_secret.txt.")
    print("Run installer queen and create a private 32+ character pairing key.")
    return
end

local inboundSequences = {}

local function signMessage(message)
    message.senderId = queenId
    message.sequence = Crypto.nextSequence("hive_out_seq.txt")
    message.issuedAt = os.epoch and os.epoch("utc") or (os.time() * 1000)
    message.auth = nil
    message.auth = Crypto.hmac(NETWORK_KEY, Crypto.canonical(message))
    return message
end

local function verifyMessage(message, sender)
    if type(message) ~= "table" or message.senderId ~= sender then return false end
    if type(message.sequence) ~= "number" or type(message.issuedAt) ~= "number"
        or type(message.auth) ~= "string" then return false end

    local now = os.epoch and os.epoch("utc") or (os.time() * 1000)
    if math.abs(now - message.issuedAt) > 60000 then return false end

    local supplied = message.auth
    message.auth = nil
    local expected = Crypto.hmac(NETWORK_KEY, Crypto.canonical(message))
    message.auth = supplied

    if supplied ~= expected then return false end
    if not Crypto.acceptSequence(sender, message.sequence) then return false end

    inboundSequences[sender] = message.sequence
    return true
end

local state = {
    drones = {},
    owner = { name = nil, uuid = nil },
    emergencyStop = false,
    infectionMode = C.infection.default_mode,
    totalConverted = 0,
    totalPurged = 0,
    totalBuilds = 0,
    lastEvent = "QUEEN_BOOT",
    playerScanStatus = "NOT_SCANNED",
    onlinePlayers = {},
    hostilePlayers = {}
}

if fs.exists(DATA_FILE) then
    local handle = fs.open(DATA_FILE, "r")
    if handle then
        local raw = handle.readAll()
        handle.close()
        local ok, saved = pcall(textutils.unserialize, raw)

        if ok and type(saved) == "table" then
            for key, value in pairs(saved) do
                state[key] = value
            end
        end
    end
end

state.drones = state.drones or {}
state.owner = state.owner or { name = nil, uuid = nil }
state.emergencyStop = state.emergencyStop == true
state.infectionMode = state.infectionMode or C.infection.default_mode
state.totalConverted = state.totalConverted or 0
state.totalPurged = state.totalPurged or 0
state.totalBuilds = state.totalBuilds or 0
state.onlinePlayers = state.onlinePlayers or {}
state.hostilePlayers = state.hostilePlayers or {}
state.raidArmed = state.raidArmed == true
state.raidModeActive = state.raidModeActive == true

-- os.clock() values cannot be carried across computer reboots.
for _, drone in pairs(state.drones) do
    drone.online = false
    drone.lastSeen = 0
end

local function saveState()
    local handle = fs.open(DATA_FILE, "w")
    if not handle then
        printError("HIVE: Could not save hive_memory.txt")
        return false
    end

    handle.write(textutils.serialize(state))
    handle.close()
    return true
end

local function countDrones()
    local total = 0
    for _ in pairs(state.drones) do total = total + 1 end
    return total
end

local function countRole(role)
    local total = 0
    for _, drone in pairs(state.drones) do
        if drone.role == role then total = total + 1 end
    end
    return total
end

local function assignRole()
    local nextIndex = countDrones() + 1
    return C.role_sequence[nextIndex] or "WORKER"
end

local function getDetector()
    local ok, detector = pcall(peripheral.find, C.player_detector_type)
    if ok then return detector end
    return nil
end

local function sendWelcome(id, drone)
    local message = signMessage({
        type = "WELCOME",
        version = C.version,
        release = C.release,
        queenId = queenId,
        role = drone.role,
        mode = state.infectionMode,
        emergencyStop = state.emergencyStop,
        ownerConfigured = state.owner.uuid ~= nil,
        scanOk = state.playerScanStatus == "ONLINE"
    })
    rednet.send(id, message, C.protocol)
end

local function broadcast(message)
    rednet.broadcast(signMessage(message), C.protocol)
end

local function drawStatus()
    print("")
    print("========== HIVE QUEEN " .. C.release .. " ==========")
    print("ID: " .. tostring(queenId) ..
        " | NETWORK: " .. (rednet.isOpen() and "ONLINE" or "OFFLINE"))
    print("Emergency: " .. (state.emergencyStop and "LATCHED" or "CLEAR"))
    print("Infection mode: " .. tostring(state.infectionMode))
    print("RAID protocol: " .. (state.raidArmed and "ARMED" or "DISARMED") ..
        (state.raidModeActive and " / OVERDRIVE ACTIVE" or ""))
    print("Registered drones: " .. tostring(countDrones()) ..
        " | Online: " .. tostring((function()
            local total = 0
            for _, drone in pairs(state.drones) do
                if drone.online then total = total + 1 end
            end
            return total
        end)()))
    print("WORKER " .. countRole("WORKER") ..
        " | BUILDER " .. countRole("BUILDER") ..
        " | SUPPLIER " .. countRole("SUPPLIER") ..
        " | SOLDIER " .. countRole("SOLDIER"))
    print("Converted blocks: " .. tostring(state.totalConverted) ..
        " | Purged blocks: " .. tostring(state.totalPurged) ..
        " | Builds: " .. tostring(state.totalBuilds))
    print("Owner: " .. tostring(state.owner.name or "NOT REGISTERED"))
    print("Player detector: " .. tostring(state.playerScanStatus))
    print("Hostile players currently detected: " .. tostring(#state.hostilePlayers))
    print("Last event: " .. tostring(state.lastEvent))
    print("====================================")
end

local function getPlayerInfo(detector, name)
    local ok, player = pcall(detector.getPlayer, name, true)
    if not ok or type(player) ~= "table" then
        ok, player = pcall(detector.getPlayer, name)
    end

    if ok and type(player) == "table" then return player end
    return nil
end

local function playerScan()
    local detector = getDetector()

    if not detector then
        state.playerScanStatus = "NO_PLAYER_DETECTOR"
        state.onlinePlayers = {}
        state.hostilePlayers = {}

        broadcast({
            type = "PLAYER_STATE",
            version = C.version,
            scanOk = false,
            ownerConfigured = state.owner.uuid ~= nil,
            ownerOnline = false,
            hostilePlayers = {}
        })

        return
    end

    local ok, players = pcall(detector.getOnlinePlayers)
    if not ok or type(players) ~= "table" then
        state.playerScanStatus = "DETECTOR_ERROR"
        state.onlinePlayers = {}
        state.hostilePlayers = {}

        broadcast({
            type = "PLAYER_STATE",
            version = C.version,
            scanOk = false,
            scanError = "DETECTOR_ERROR",
            ownerConfigured = state.owner.uuid ~= nil,
            ownerOnline = false,
            hostilePlayers = {}
        })

        saveState()
        return
    end

    local online = {}
    local hostile = {}
    local ownerOnline = false
    local ownerPosition = nil

    for _, value in pairs(players) do
        local name = type(value) == "string" and value or
            (type(value) == "table" and value.name or nil)

        if type(name) == "string" then
            local details = type(value) == "table" and value or nil
            if not details or not details.uuid
                or type(details.x) ~= "number"
                or type(details.y) ~= "number"
                or type(details.z) ~= "number" then
                local resolved = getPlayerInfo(detector, name)
                if resolved then details = resolved end
            end

            local uuid = details and details.uuid or nil
            local item = {
                name = details and details.name or name,
                uuid = uuid,
                dimension = details and details.dimension or nil
            }

            online[#online + 1] = item

            local uuidMatchesOwner = state.owner.uuid and uuid
                and uuid == state.owner.uuid
            local unresolvedOwnerName = state.owner.uuid and not uuid
                and state.owner.name
                and string.lower(name) == string.lower(state.owner.name)

            if uuidMatchesOwner or unresolvedOwnerName then
                -- If the registered username is visible but UUID/position lookup
                -- is incomplete, treat the owner as nearby/unknown and fail closed.
                ownerOnline = true

                if details and type(details.x) == "number"
                    and type(details.y) == "number"
                    and type(details.z) == "number"
                    and type(details.dimension) == "string" then
                    ownerPosition = {
                        x = details.x,
                        y = details.y,
                        z = details.z,
                        dimension = details.dimension
                    }
                end
            elseif state.owner.uuid and uuid then
                hostile[#hostile + 1] = item
            end
        end
    end

    state.onlinePlayers = online
    state.hostilePlayers = hostile
    state.playerScanStatus = "ONLINE"

    local raidModeChanged = false
    if state.raidArmed and #hostile > 0 and not state.emergencyStop then
        if not state.raidModeActive then
            state.preRaidMode = state.infectionMode
            state.raidModeActive = true
            raidModeChanged = true
        end
        if state.infectionMode ~= "OVERDRIVE" then
            state.infectionMode = "OVERDRIVE"
            raidModeChanged = true
        end
    elseif state.raidModeActive and #hostile == 0 then
        state.raidModeActive = false
        state.infectionMode = state.preRaidMode or C.infection.default_mode
        state.preRaidMode = nil
        raidModeChanged = true
    end

    broadcast({
        type = "PLAYER_STATE",
        version = C.version,
        scanOk = true,
        ownerConfigured = state.owner.uuid ~= nil,
        ownerOnline = ownerOnline,
        ownerPosition = ownerPosition,
        hostilePlayers = hostile,
        scannedAt = os.clock()
    })

    if #hostile > 0 then
        state.lastEvent = "HOSTILE_PLAYER_DETECTED"
    elseif raidModeChanged then
        state.lastEvent = "RAID_PROTOCOL_STANDBY"
    end

    if raidModeChanged then
        broadcast({
            type = "HIVE_MODE",
            version = C.version,
            mode = state.infectionMode,
            raidActive = state.raidModeActive,
            reason = state.raidModeActive and "HOSTILE_PLAYER_DETECTED" or "HOSTILES_CLEAR"
        })
    end

    saveState()
end

local function handleJoin(sender, message)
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
    if type(message.label) == "string" then
        drone.label = string.sub(message.label, 1, 24)
    end
    drone.device = message.device or "TURTLE"

    sendWelcome(sender, drone)
    state.lastEvent = "DRONE_JOINED_" .. tostring(sender)
    saveState()
end

local function handleHeartbeat(sender, message)
    local drone = state.drones[sender]

    if not drone then
        handleJoin(sender, message)
        drone = state.drones[sender]
    end

    drone.online = true
    drone.lastSeen = os.clock()
    drone.label = type(message.label) == "string" and
        string.sub(message.label, 1, 24) or drone.label
    drone.fuel = message.fuel or drone.fuel or "?"
    drone.task = message.task or "IDLE"
    drone.device = message.device or "TURTLE"
    drone.mode = message.mode or state.infectionMode

    rednet.send(sender, signMessage({
        type = "ACK",
        version = C.version,
        mode = state.infectionMode,
        emergencyStop = state.emergencyStop,
        ownerConfigured = state.owner.uuid ~= nil,
        scanOk = state.playerScanStatus == "ONLINE"
    }), C.protocol)
end

local function handleReport(sender, message)
    local drone = state.drones[sender]
    if not drone then return end

    drone.lastSeen = os.clock()
    drone.online = true
    state.lastEvent = tostring(message.event or "DRONE_REPORT")

    if message.event == "INFECTION_CONVERTED" then
        state.totalConverted = state.totalConverted + 1
    elseif message.event == "PURGED_BLOCK" then
        state.totalPurged = state.totalPurged + 1
    elseif message.event == "BUILD_COMPLETE" then
        state.totalBuilds = state.totalBuilds + 1
    elseif message.event == "HOSTILE_PLAYER_ALERT" then
        state.lastEvent = "HOSTILE_PLAYER_ALERT"
    end

    if message.block or message.original then
        state.lastEvent = state.lastEvent .. ": " ..
            tostring(message.original or message.block)
    end

    saveState()
end

local function handleMessage(sender, message)
    if type(message) ~= "table" or message.version ~= C.version
        or not verifyMessage(message, sender) then return end

    if message.type == "JOIN" then
        handleJoin(sender, message)
    elseif message.type == "HEARTBEAT" then
        handleHeartbeat(sender, message)
    elseif message.type == "REPORT" then
        handleReport(sender, message)
    elseif message.type == "GOODBYE" then
        local drone = state.drones[sender]
        if drone then
            drone.online = false
            drone.lastSeen = os.clock()
            state.lastEvent = "DRONE_STOPPED_" .. tostring(sender)
            saveState()
        end
    end
end

local function commandHelp()
    print("HIVE COMMANDS")
    print("  status                 Show colony status")
    print("  players                Show detected players and owner status")
    print("  owner <username>       Register exactly one protected player by UUID")
    print("  owner clear            Remove the registered owner")
    print("  mode biomass           Convert Spore/mycelium/sculk targets")
    print("  mode world confirm     Convert configured natural terrain")
    print("  mode overdrive confirm Six-sided infection and wider expansion")
    print("  raid arm               Auto-enable OVERDRIVE when hostile players are detected")
    print("  raid disarm            Disable automatic hostile-player response")
    print("  raid status            Show automatic response state")
    print("  mode off               Disable all block conversion")
    print("  role <id> <role>       Change a drone role")
    print("  recover <id>           Authorize saved-route recovery for a Worker")
    print("  shutdown               Latch emergency stop on every drone")
    print("  resume                 Clear emergency stop and allow drones to restart")
    print("  help                   Show this help")
    print("")
    print("PvP attacks are disabled in this release. Hostile players are detected and reported.")
end

local function commandOwner(name)
    local detector = getDetector()
    if not detector then
        printError("No player_detector peripheral is connected to the Queen.")
        return
    end

    local player = getPlayerInfo(detector, name)
    if not player or type(player.uuid) ~= "string" then
        printError("Could not resolve a UUID. The player must be online and visible to the detector.")
        return
    end

    state.owner.name = player.name or name
    state.owner.uuid = player.uuid
    state.lastEvent = "OWNER_REGISTERED_" .. tostring(state.owner.name)
    saveState()
    playerScan()

    print("Protected player registered:")
    print("Name: " .. tostring(state.owner.name))
    print("UUID: " .. tostring(state.owner.uuid))
    print("Only this UUID is trusted by HIVE.")
end

local function setMode(mode)
    mode = string.upper(mode or "")

    if not C.infection.modes[mode] then
        printError("Mode must be BIOMASS, WORLD, or OFF.")
        return
    end

    if mode == "WORLD" or mode == "OVERDRIVE" then
        print("WARNING: " .. mode .. " replaces configured natural terrain with HIVE blocks.")
        print("OVERDRIVE also converts side faces and expands the Worker patrol radius.")
        print("Use this only in a backed-up test world.")
    end

    if state.raidModeActive and mode ~= "OVERDRIVE" then
        state.preRaidMode = mode
        state.infectionMode = "OVERDRIVE"
        print("Base mode saved as " .. mode .. "; RAID keeps OVERDRIVE active while hostile players are detected.")
    else
        state.infectionMode = mode
    end
    state.lastEvent = "INFECTION_MODE_" .. mode
    saveState()

    broadcast({
        type = "HIVE_MODE",
        version = C.version,
        mode = mode
    })

    print("HIVE infection mode set to " .. mode)
end

local function emergencyShutdown()
    state.emergencyStop = true
    state.lastEvent = "EMERGENCY_SHUTDOWN"
    saveState()

    broadcast({
        type = "HIVE_STOP",
        version = C.version,
        reason = "QUEEN_EMERGENCY_SHUTDOWN"
    })

    printError("EMERGENCY STOP LATCHED. All online drones have been ordered to stop.")
    print("New or reconnecting drones will remain in safe hold until 'resume'.")
end

local function resumeHive()
    state.emergencyStop = false
    state.lastEvent = "EMERGENCY_STOP_CLEARED"
    saveState()

    broadcast({
        type = "HIVE_RESUME",
        version = C.version
    })

    print("Emergency latch cleared. Drones may reconnect and resume their assigned roles.")
end

local function reassignRole(id, role)
    id = tonumber(id)
    role = string.upper(role or "")

    if not id or not C.valid_roles[role] then
        printError("Usage: role <computer_id> <WORKER|BUILDER|SUPPLIER|SOLDIER>")
        return
    end

    local drone = state.drones[id]
    if not drone then
        printError("That drone ID is not registered.")
        return
    end

    drone.role = role
    drone.online = drone.online == true
    state.lastEvent = "ROLE_ASSIGNED_" .. tostring(id) .. "_" .. role
    saveState()

    rednet.send(id, signMessage({
        type = "ROLE_UPDATE",
        version = C.version,
        role = role
    }), C.protocol)

    print("Drone " .. tostring(id) .. " will run role " .. role .. " after its current role exits.")
end

local function showPlayers()
    print("PLAYER DETECTOR: " .. tostring(state.playerScanStatus))
    print("OWNER: " .. tostring(state.owner.name or "NOT REGISTERED"))

    for _, player in ipairs(state.onlinePlayers) do
        local status = "UNVERIFIED"
        if state.owner.uuid and player.uuid == state.owner.uuid then
            status = "PROTECTED"
        elseif state.owner.uuid and player.uuid then
            status = "HOSTILE"
        end

        print(" - " .. tostring(player.name) .. " [" .. status .. "]")
        if player.uuid then print("   UUID: " .. player.uuid) end
        if player.dimension then print("   Dimension: " .. player.dimension) end
    end

    if #state.onlinePlayers == 0 then print("No player records available.") end
end

local function processCommand(line)
    local args = {}
    for value in string.gmatch(line or "", "%S+") do
        args[#args + 1] = value
    end

    local command = string.lower(args[1] or "")

    if command == "help" then
        commandHelp()
    elseif command == "status" then
        drawStatus()
    elseif command == "players" then
        playerScan()
        showPlayers()
    elseif command == "owner" then
        if string.lower(args[2] or "") == "clear" then
            state.owner = { name = nil, uuid = nil }
            state.lastEvent = "OWNER_CLEARED"
            saveState()
            print("Owner whitelist cleared. Hostile classification is disabled until a new owner is registered.")
        elseif args[2] then
            commandOwner(args[2])
        else
            print("Usage: owner <online Minecraft username> | owner clear")
        end
    elseif command == "mode" then
        local requestedMode = string.upper(args[2] or "")
        if (requestedMode == "WORLD" or requestedMode == "OVERDRIVE")
            and string.lower(args[3] or "") ~= "confirm" then
            printError("This mode is destructive. Type: mode " ..
                string.lower(requestedMode) .. " confirm")
        else
            setMode(requestedMode)
        end
    elseif command == "raid" then
        local action = string.lower(args[2] or "")
        if action == "arm" then
            state.raidArmed = true
            state.lastEvent = "RAID_PROTOCOL_ARMED"
            saveState()
            print("RAID protocol ARMED. Detected non-owner players will trigger OVERDRIVE.")
            print("Owner UUID protection and Worker proximity exclusion remain active.")
        elseif action == "disarm" then
            state.raidArmed = false
            if state.raidModeActive then
                state.raidModeActive = false
                state.infectionMode = state.preRaidMode or C.infection.default_mode
                state.preRaidMode = nil
                broadcast({
                    type = "HIVE_MODE",
                    version = C.version,
                    mode = state.infectionMode,
                    raidActive = false,
                    reason = "RAID_DISARMED"
                })
            end
            state.lastEvent = "RAID_PROTOCOL_DISARMED"
            saveState()
            print("RAID protocol DISARMED. Normal infection mode restored.")
        elseif action == "status" then
            print("RAID armed: " .. tostring(state.raidArmed))
            print("OVERDRIVE active: " .. tostring(state.raidModeActive))
            print("Base mode: " .. tostring(state.preRaidMode or state.infectionMode))
        else
            print("Usage: raid arm | raid disarm | raid status")
        end
    elseif command == "shutdown" then
        emergencyShutdown()
    elseif command == "resume" then
        resumeHive()
    elseif command == "role" then
        reassignRole(args[2], args[3])
    elseif command == "recover" then
        local id = tonumber(args[2])
        local drone = id and state.drones[id] or nil

        if state.emergencyStop then
            printError("Cannot authorize recovery while the emergency stop is latched.")
        elseif not id or not drone then
            printError("Usage: recover <registered_worker_id>")
        elseif drone.task ~= "RECOVERY_WAITING_FOR_OPERATOR" then
            printError("Worker is not waiting for route recovery. Reboot it without moving it first.")
        elseif drone.role ~= "WORKER" then
            printError("Recovery is only available for a registered WORKER.")
        elseif not drone.online then
            printError("Worker is offline. Reconnect it before requesting recovery.")
        else
            rednet.send(id, signMessage({
                type = "HIVE_RECOVER",
                version = C.version
            }), C.protocol)
            print("Recovery authorization sent to Worker " .. tostring(id) ..
                ". Only use this after confirming it has not been manually moved.")
        end
    elseif command == "exit" then
        print("The Queen cannot exit while the hive is running. Use shutdown to stop drones, then Ctrl+T.")
    elseif command ~= "" then
        printError("Unknown command. Type help.")
    end
end

peripheral.find("modem", rednet.open)

if not rednet.isOpen() then
    printError("HIVE QUEEN: No modem is open.")
    print("Attach a wireless modem and restart.")
    return
end

rednet.host(C.protocol, "HIVE_QUEEN")
saveState()

print("HIVE QUEEN " .. C.release .. " ONLINE")
print("Registered drones: " .. tostring(countDrones()))
print("Emergency latch: " .. (state.emergencyStop and "ON" or "OFF"))
print("Infection mode: " .. tostring(state.infectionMode))
print("Type help for Queen commands.")
write("HIVE> ")

local function networkLoop()
    while true do
        local sender, message = rednet.receive(C.protocol, 1)
        if sender and message then
            handleMessage(sender, message)
        end

        local now = os.clock()
        for _, drone in pairs(state.drones) do
            if drone.online and now - (drone.lastSeen or 0) > C.heartbeat_timeout then
                drone.online = false
                state.lastEvent = "DRONE_TIMEOUT_" .. tostring(drone.label)
                saveState()
            end
        end
    end
end

local function playerLoop()
    while true do
        playerScan()
        sleep(C.player_scan_interval)
    end
end

local function commandLoop()
    while true do
        local line = read()
        processCommand(line)
        write("HIVE> ")
    end
end

parallel.waitForAll(networkLoop, playerLoop, commandLoop)
