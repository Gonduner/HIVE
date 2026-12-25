-- HIVE SHARED LIBRARY
-- Used by all autonomous turtle roles.

local C = require("hive_config")
local H = {}

function H.openNetwork()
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

function H.isPurgeTarget(name)
    return type(name) == "string" and C.purge_blocks[name] == true
end

function H.isContainer(name)
    return type(name) == "string" and C.container_blocks[name] == true
end

function H.sendHeartbeat(queenId, role, task)
    if not queenId or not rednet.isOpen() then return false end

    return rednet.send(queenId, {
        type = "HEARTBEAT",
        version = C.version,
        label = os.getComputerLabel() or ("HIVE_DRONE_" .. os.getComputerID()),
        device = "TURTLE",
        role = role,
        task = task or "IDLE",
        fuel = H.fuelLevel()
    }, C.protocol)
end

function H.report(queenId, event, details)
    if not queenId or not rednet.isOpen() then return false end

    local message = {
        type = "REPORT",
        version = C.version,
        event = event,
        label = os.getComputerLabel() or ("HIVE_DRONE_" .. os.getComputerID())
    }

    if type(details) == "table" then
        for key, value in pairs(details) do
            message[key] = value
        end
    end

    return rednet.send(queenId, message, C.protocol)
end

function H.findFuelSlot()
    for slot = 1, 16 do
        local detail = turtle.getItemDetail(slot)
        if detail and H.isFuelItem(detail.name) then
            return slot
        end
    end
    return nil
end

function H.findEmptySlot()
    for slot = 1, 16 do
        if turtle.getItemCount(slot) == 0 then
            return slot
        end
    end
    return nil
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
            turtle.refuel()
            level = H.fuelLevel()
        end
    end

    return level == "unlimited" or level >= target
end

-- The fuel chest must be directly behind the turtle and contain fuel items only.
-- The turtle faces its work area; this function turns around and then restores facing.
function H.refuelFromRearChest(target)
    target = target or 1000
    H.refuelFromInventory(target)

    local level = H.fuelLevel()
    if level == "unlimited" or level >= target then return true end

    turtle.turnLeft()
    turtle.turnLeft()

    local exists, block = turtle.inspect()
    if exists and block and H.isContainer(block.name) then
        for attempt = 1, 8 do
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

-- The material chest must be directly to the turtle's left.
-- Items are never dropped unless a recognised container is inspected there.
function H.depositToLeftChest()
    turtle.turnLeft()

    local exists, block = turtle.inspect()
    local deposited = 0

    if exists and block and H.isContainer(block.name) then
        for slot = 1, 16 do
            local detail = turtle.getItemDetail(slot)
            if detail and not H.isFuelItem(detail.name) then
                turtle.select(slot)
                if turtle.drop() then
                    deposited = deposited + 1
                end
            end
        end
    end

    turtle.turnRight()
    return deposited
end

function H.findBuildSlot()
    for _, wanted in ipairs(C.build_priority) do
        for slot = 1, 16 do
            local detail = turtle.getItemDetail(slot)
            if detail and detail.name == wanted then
                return slot
            end
        end
    end
    return nil
end

function H.countBuildBlocks()
    local count = 0
    for slot = 1, 16 do
        local detail = turtle.getItemDetail(slot)
        if detail then
            for _, wanted in ipairs(C.build_priority) do
                if detail.name == wanted then
                    count = count + detail.count
                    break
                end
            end
        end
    end
    return count
end

function H.placeBuildBlock(side)
    local slot = H.findBuildSlot()
    if not slot then return false, "No approved building block in inventory." end

    turtle.select(slot)

    if side == "up" then return turtle.placeUp() end
    if side == "down" then return turtle.placeDown() end
    return turtle.place()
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

function H.clearFront(queenId)
    local exists, block = turtle.inspect()
    if not exists then return true, nil end

    if not block or not H.isPurgeTarget(block.name) then
        return false, block and block.name or "UNKNOWN_BLOCK"
    end

    local ok, reason = turtle.dig()
    if not ok then
        return false, (block.name or "UNKNOWN_BLOCK") .. ": " .. tostring(reason)
    end

    if queenId then
        H.report(queenId, "PURGED_BLOCK", { block = block.name })
    end

    sleep(C.worker.dig_delay)

    if turtle.detect() then
        return false, block.name .. " remains after digging"
    end

    return true, block.name
end

function H.pollQueen(queenId)
    local sender, message = rednet.receive(C.protocol, 0)
    if sender ~= queenId or type(message) ~= "table" then return nil end
    if message.version ~= C.version then return nil end

    if message.type == "HIVE_STOP" then return "STOP" end
    if message.type == "HIVE_PAUSE" then return "PAUSE" end
    if message.type == "HIVE_RESUME" then return "RESUME" end

    return nil
end

return H
