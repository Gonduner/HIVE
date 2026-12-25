-- HIVE SHARED LIBRARY
-- Release 3.0.0. Keep all turtle safety, inventory and network helpers here.

local C = require("hive_config")
local Crypto = require("hive_crypto")
local H = {
    lastQueenAck = os.clock(),
    lastHeartbeat = 0,
    emergency = false,
    roleChanged = false,
    recoveryRequested = false,
    lastSequences = {},
    ownerState = {
        configured = false,
        scanOk = false,
        online = false,
        position = nil,
        lastScan = 0
    }
}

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

H.networkKey = loadNetworkKey()

function H.signMessage(message)
    if type(message) ~= "table" or not H.networkKey then return false end

    message.senderId = os.getComputerID()
    message.sequence = Crypto.nextSequence("hive_out_seq.txt")
    message.issuedAt = os.epoch and os.epoch("utc") or (os.time() * 1000)
    message.auth = nil
    message.auth = Crypto.hmac(H.networkKey, Crypto.canonical(message))
    return true
end

function H.verifyMessage(message, expectedSender)
    if type(message) ~= "table" or not H.networkKey then return false end
    if message.senderId ~= expectedSender then return false end
    if type(message.sequence) ~= "number" then return false end
    if type(message.issuedAt) ~= "number" or type(message.auth) ~= "string" then return false end

    local now = os.epoch and os.epoch("utc") or (os.time() * 1000)
    if math.abs(now - message.issuedAt) > 60000 then return false end

    local supplied = message.auth
    message.auth = nil
    local expected = Crypto.hmac(H.networkKey, Crypto.canonical(message))
    message.auth = supplied

    if supplied ~= expected then return false end

    local accepted = Crypto.acceptSequence(expectedSender, message.sequence)
    if not accepted then return false end

    H.lastSequences[expectedSender] = message.sequence
    return true
end

local function safeString(value)
    if value == nil then return "nil" end
    return tostring(value)
end

function H.openNetwork()
    if not H.networkKey then
        return false, "Missing hive_secret.txt pairing key."
    end

    peripheral.find("modem", rednet.open)
    return rednet.isOpen()
end

function H.fuelLevel()
    if not turtle then return 0 end
    return turtle.getFuelLevel()
end

function H.isFuelItem(name)
    return type(name) == "string" and C.fuel_items[name] == true
end

function H.isToolItem(name)
    if type(name) ~= "string" then return false end

    local suffixes = {
        "_pickaxe", "_axe", "_shovel", "_hoe",
        "_sword", "_shears", "_brush", "_wrench"
    }

    for _, suffix in ipairs(suffixes) do
        if string.sub(name, -#suffix) == suffix then
            return true
        end
    end

    return false
end

function H.isContainer(name)
    return type(name) == "string" and C.container_blocks[name] == true
end

function H.isSoftClearTarget(name)
    return type(name) == "string" and C.soft_clear_blocks[name] == true
end

function H.isInfectionTarget(name, mode)
    if type(name) ~= "string" then return false end
    if mode == "OFF" then return false end
    if C.infection.biomass_targets[name] then return true end
    if (mode == "WORLD" or mode == "OVERDRIVE")
        and C.infection.world_targets[name] then return true end
    return false
end

function H.isHiveBlock(name)
    if type(name) ~= "string" then return false end
    for _, wanted in ipairs(C.infection.palette) do
        if name == wanted then return true end
    end
    return false
end

function H.isFloorBlock(name)
    return H.isHiveBlock(name)
end

function H.isBuildBlock(name)
    if type(name) ~= "string" then return false end
    for _, wanted in ipairs(C.build_priority) do
        if name == wanted then return true end
    end
    return false
end

function H.saveTable(path, value)
    local handle = fs.open(path, "w")
    if not handle then return false end
    handle.write(textutils.serialize(value))
    handle.close()
    return true
end

function H.loadTable(path, fallback)
    if not fs.exists(path) then return fallback end

    local handle = fs.open(path, "r")
    if not handle then return fallback end

    local raw = handle.readAll()
    handle.close()

    local ok, value = pcall(textutils.unserialize, raw)
    if ok and type(value) == "table" then return value end
    return fallback
end

function H.getMode()
    local data = H.loadTable("hive_mode.txt", {
        mode = C.infection.default_mode
    })
    local mode = string.upper(safeString(data.mode or C.infection.default_mode))
    if not C.infection.modes[mode] then
        return C.infection.default_mode
    end
    return mode
end

function H.setMode(mode)
    mode = string.upper(safeString(mode))
    if not C.infection.modes[mode] then return false end
    return H.saveTable("hive_mode.txt", { mode = mode })
end

function H.countEmptySlots()
    local count = 0
    for slot = 1, 16 do
        if turtle.getItemCount(slot) == 0 then count = count + 1 end
    end
    return count
end

function H.countSalvageSlots()
    local count = 0
    for slot = 1, 16 do
        local detail = turtle.getItemDetail(slot)
        if detail and not H.isFuelItem(detail.name)
            and not H.isHiveBlock(detail.name)
            and not H.isToolItem(detail.name) then
            count = count + 1
        end
    end
    return count
end

function H.findEmptySlot()
    for slot = 1, 16 do
        if turtle.getItemCount(slot) == 0 then return slot end
    end
    return nil
end

function H.findHiveMaterialSlot()
    for _, wanted in ipairs(C.infection.palette) do
        for slot = 1, 16 do
            local detail = turtle.getItemDetail(slot)
            if detail and detail.name == wanted then return slot end
        end
    end
    return nil
end

function H.countBuildBlocks()
    local count = 0
    for slot = 1, 16 do
        local detail = turtle.getItemDetail(slot)
        if detail and H.isBuildBlock(detail.name) then
            count = count + detail.count
        end
    end
    return count
end

function H.findBuildSlot()
    for _, wanted in ipairs(C.build_priority) do
        for slot = 1, 16 do
            local detail = turtle.getItemDetail(slot)
            if detail and detail.name == wanted then return slot end
        end
    end
    return nil
end

function H.sendHeartbeat(queenId, role, task)
    if not queenId or not rednet.isOpen() then return false end

    H.lastHeartbeat = os.clock()

    local message = {
        type = "HEARTBEAT",
        version = C.version,
        release = C.release,
        label = os.getComputerLabel() or ("HIVE_DRONE_" .. os.getComputerID()),
        device = "TURTLE",
        role = role,
        task = task or "IDLE",
        fuel = H.fuelLevel(),
        mode = H.getMode(),
        salvageSlots = H.countSalvageSlots()
    }

    H.signMessage(message)
    return rednet.send(queenId, message, C.protocol)
end

function H.report(queenId, event, details)
    if not queenId or not rednet.isOpen() then return false end

    local message = {
        type = "REPORT",
        version = C.version,
        label = os.getComputerLabel() or ("HIVE_DRONE_" .. os.getComputerID()),
        event = event
    }

    if type(details) == "table" then
        for key, value in pairs(details) do
            message[key] = value
        end
    end

    H.signMessage(message)
    return rednet.send(queenId, message, C.protocol)
end

-- Process queued messages from the Queen. Returns STOP, ROLE_CHANGED, or nil.
function H.processMessages(queenId)
    local result = nil

    while true do
        local sender, message = rednet.receive(C.protocol, 0)
        if not sender then break end

        if sender == queenId and type(message) == "table"
            and message.version == C.version
            and H.verifyMessage(message, sender) then

            if message.type == "ACK" then
                H.lastQueenAck = os.clock()
                if message.mode then H.setMode(message.mode) end
                H.ownerState.configured = message.ownerConfigured == true

                H.emergency = message.emergencyStop == true
                if H.emergency then
                    result = "STOP"
                end

            elseif message.type == "PLAYER_STATE" then
                H.ownerState.configured = message.ownerConfigured == true
                H.ownerState.scanOk = message.scanOk == true
                H.ownerState.online = message.ownerOnline == true
                H.ownerState.position = message.ownerPosition
                H.ownerState.lastScan = os.clock()

            elseif message.type == "HIVE_STOP" then
                H.emergency = true
                result = "STOP"

            elseif message.type == "ROLE_UPDATE" then
                H.roleChanged = true
                result = "ROLE_CHANGED"

            elseif message.type == "HIVE_MODE" then
                if message.mode then H.setMode(message.mode) end

            elseif message.type == "HIVE_RESUME" then
                H.emergency = false
                H.lastQueenAck = os.clock()

            elseif message.type == "HIVE_RECOVER" then
                H.recoveryRequested = true
                result = "RECOVER"
            end
        end
    end

    if H.emergency then return "STOP" end
    if H.roleChanged then return "ROLE_CHANGED" end
    if H.recoveryRequested then
        H.recoveryRequested = false
        return "RECOVER"
    end
    return result
end

function H.checkQueenLease()
    return not H.emergency and
        (os.clock() - H.lastQueenAck) <= C.heartbeat_timeout
end

-- Fail-closed spatial safety check for the single whitelisted owner.
-- Requires a fresh Player Detector scan and GPS whenever the owner is online
-- in the Worker's configured dimension.
function H.ownerClearance(extraRadius)
    if not C.owner_safety or not C.owner_safety.enabled then
        return true, "OWNER_SAFETY_DISABLED"
    end

    local state = H.ownerState

    if not state.configured then
        return false, "OWNER_NOT_REGISTERED"
    end

    if not state.scanOk or (os.clock() - (state.lastScan or 0)) > C.owner_safety.scan_max_age then
        return false, "PLAYER_SCAN_UNAVAILABLE_OR_STALE"
    end

    if not state.online then
        return true, "OWNER_OFFLINE"
    end

    local position = state.position
    if type(position) ~= "table"
        or type(position.x) ~= "number"
        or type(position.y) ~= "number"
        or type(position.z) ~= "number" then
        return false, "OWNER_POSITION_UNKNOWN"
    end

    local workerDimension = C.owner_safety.dimension
    if type(position.dimension) ~= "string" then
        return false, "OWNER_DIMENSION_UNKNOWN"
    end

    if workerDimension and position.dimension ~= workerDimension then
        return true, "OWNER_IN_OTHER_DIMENSION"
    end

    if not gps or type(gps.locate) ~= "function" then
        return false, "GPS_API_UNAVAILABLE"
    end

    local ok, x, y, z = pcall(gps.locate, 2, false)
    if not ok or type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
        return false, "GPS_POSITION_UNAVAILABLE"
    end

    local dx = x - position.x
    local dy = y - position.y
    local dz = z - position.z
    local radius = tonumber(C.owner_safety.radius) or 24
    radius = radius + math.max(0, tonumber(extraRadius) or 0)

    if dx * dx + dy * dy + dz * dz <= radius * radius then
        return false, "OWNER_WITHIN_SAFE_RADIUS"
    end

    return true, "OWNER_CLEAR"
end

function H.refuelFromInventory(target)
    target = target or 1000
    local level = H.fuelLevel()

    if level == "unlimited" then return true end

    for slot = 1, 16 do
        if level >= target then break end

        local detail = turtle.getItemDetail(slot)
        if detail and H.isFuelItem(detail.name) then
            turtle.select(slot)

            -- Consume from the whole stack until the target is reached or
            -- this slot is empty. The old one-item-per-slot logic stranded
            -- turtles carrying a large coal stack in a single slot.
            while turtle.getItemCount(slot) > 0 and level < target do
                local consumed = turtle.refuel(1)
                if not consumed then break end
                level = H.fuelLevel()
                if level == "unlimited" then return true end
            end
        end
    end

    return level == "unlimited" or level >= target
end

-- The fuel chest must be directly behind the turtle and contain only approved fuel items.
function H.refuelFromRearChest(target)
    target = target or 1000
    H.refuelFromInventory(target)

    local level = H.fuelLevel()
    if level == "unlimited" or level >= target then return true end

    turtle.turnLeft()
    turtle.turnLeft()

    local exists, block = turtle.inspect()
    if exists and block and H.isContainer(block.name) then
        for _ = 1, 8 do
            level = H.fuelLevel()
            if level == "unlimited" or level >= target then break end

            H.refuelFromInventory(target)
            level = H.fuelLevel()
            if level == "unlimited" or level >= target then break end

            local empty = H.findEmptySlot()
            if not empty then break end

            turtle.select(empty)
            if not turtle.suck(16) then break end
            H.refuelFromInventory(target)
        end
    end

    turtle.turnRight()
    turtle.turnRight()

    level = H.fuelLevel()
    return level == "unlimited" or level >= target
end

-- Material chest directly to the turtle's left.
-- Fuel, infection palette, tools, and reserved black blocks are preserved.
function H.depositToLeftChest()
    turtle.turnLeft()

    local exists, block = turtle.inspect()
    local depositedItems = 0

    if exists and block and H.isContainer(block.name) then
        for slot = 1, 16 do
            local detail = turtle.getItemDetail(slot)

            if detail and not H.isFuelItem(detail.name)
                and not H.isHiveBlock(detail.name)
                and not H.isToolItem(detail.name) then

                local before = turtle.getItemCount(slot)
                turtle.select(slot)
                turtle.drop()
                local after = turtle.getItemCount(slot)
                depositedItems = depositedItems + (before - after)
            end
        end

        local remaining = 0
        for slot = 1, 16 do
            local detail = turtle.getItemDetail(slot)
            if detail and not H.isFuelItem(detail.name)
                and not H.isHiveBlock(detail.name)
                and not H.isToolItem(detail.name) then
                remaining = remaining + detail.count
            end
        end

        turtle.turnRight()

        if remaining > 0 then
            return depositedItems, "CHEST_FULL_OR_ITEMS_REMAIN"
        end
        return depositedItems, "OK"
    end

    turtle.turnRight()
    return 0, "NO_OUTPUT_CHEST"
end

local function inspectSide(side)
    if side == "up" then return turtle.inspectUp() end
    if side == "down" then return turtle.inspectDown() end
    return turtle.inspect()
end

local function digSide(side)
    if side == "up" then return turtle.digUp() end
    if side == "down" then return turtle.digDown() end
    return turtle.dig()
end

local function placeSide(side)
    if side == "up" then return turtle.placeUp() end
    if side == "down" then return turtle.placeDown() end
    return turtle.place()
end

-- Replace an infection target with a black HIVE palette block.
-- No target is broken unless a replacement block is already in inventory.
function H.convertSide(side, queenId)
    local mode = H.getMode()
    if mode == "OFF" then return true, nil end

    local exists, block = inspectSide(side)
    if not exists or not block then return true, nil end
    if not H.isInfectionTarget(block.name, mode) then return true, nil end

    local slot = H.findHiveMaterialSlot()
    if not slot then
        return false, "NO_HIVE_PALETTE_BLOCK"
    end

    local dug, reason = digSide(side)
    if not dug then
        return false, "DIG_FAILED: " .. safeString(reason)
    end

    turtle.select(slot)
    local placed, placeReason = placeSide(side)

    if not placed then
        H.report(queenId, "CONVERSION_PLACE_FAILED", {
            block = block.name,
            surface = side,
            reason = safeString(placeReason)
        })
        return false, "PLACE_FAILED: " .. safeString(placeReason)
    end

    H.report(queenId, "INFECTION_CONVERTED", {
        original = block.name,
        replacement = turtle.getItemDetail(slot) and turtle.getItemDetail(slot).name or "HIVE_BLOCK",
        surface = side,
        mode = mode
    })

    sleep(C.worker.dig_delay)
    return true, block.name
end

-- Clear selected low vegetation only. Unknown plants and solid blocks stay protected.
function H.clearSoftFront(queenId)
    local exists, block = turtle.inspect()
    if not exists then return true, nil end
    if not block then return false, "UNKNOWN_BLOCK" end
    if not H.isSoftClearTarget(block.name) then return false, block.name end

    local ok, reason = turtle.dig()
    if not ok then
        return false, "VEGETATION_DIG_FAILED: " .. safeString(reason)
    end

    H.report(queenId, "VEGETATION_CLEARED", { block = block.name })
    sleep(C.worker.dig_delay)

    if turtle.detect() then
        return false, "VEGETATION_REMAINS: " .. block.name
    end

    return true, block.name
end

function H.clearOrConvertFront(queenId)
    local exists, block = turtle.inspect()
    if not exists then return true, nil, nil end
    if not block then return false, "UNKNOWN_BLOCK", nil end

    if H.isInfectionTarget(block.name, H.getMode()) then
        local ok, nameOrReason = H.convertSide("front", queenId)
        if ok then return true, nameOrReason, nil end
        return false, nameOrReason, nil
    end

    local ok, nameOrReason = H.clearSoftFront(queenId)
    if ok then return true, nil, nameOrReason end
    return false, nameOrReason, nil
end

function H.convertCurrentCell(queenId)
    local okDown, downResult = H.convertSide("down", queenId)
    if not okDown then return false, downResult end

    local okUp, upResult = H.convertSide("up", queenId)
    if not okUp then return false, upResult end

    local converted = 0
    if downResult then converted = converted + 1 end
    if upResult then converted = converted + 1 end
    return true, converted
end

function H.placeBuildBlock(side)
    local slot = H.findBuildSlot()
    if not slot then return false, "NO_APPROVED_BUILD_BLOCK" end

    turtle.select(slot)
    if side == "up" then return turtle.placeUp() end
    if side == "down" then return turtle.placeDown() end
    return turtle.place()
end

function H.pollQueen(queenId)
    return H.processMessages(queenId)
end

function H.safeShutdownWait(queenId)
    while true do
        H.sendHeartbeat(queenId, "SAFE_HOLD", "EMERGENCY_STOP")
        local command = H.processMessages(queenId)
        if command == "ROLE_CHANGED" then return "ROLE_CHANGED" end

        if H.checkQueenLease() == false then
            -- Stay still if the Queen is unreachable. Do not autonomously resume.
            sleep(1)
        else
            sleep(0.5)
        end
    end
end

return H
