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

function H.isSoftClearTarget(name)
    return type(name) == "string" and C.soft_clear_blocks[name] == true
end

function H.isContainer(name)
    return type(name) == "string" and C.container_blocks[name] == true
end

function H.isFloorBlock(name)
    if type(name) ~= "string" then return false end
    for _, wanted in ipairs(C.floor_priority) do
        if name == wanted then return true end
    end
    return false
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

function H.findEmptySlot()
    for slot = 1, 16 do
        if turtle.getItemCount(slot) == 0 then return slot end
    end
    return nil
end

function H.countSalvageSlots()
    local count = 0
    for slot = 1, 16 do
        local detail = turtle.getItemDetail(slot)
        if detail and not H.isFuelItem(detail.name)
            and not H.isFloorBlock(detail.name)
            and not H.isToolItem(detail.name) then
            count = count + 1
        end
    end
    return count
end

function H.findFloorSlot()
    for _, wanted in ipairs(C.floor_priority) do
        for slot = 1, 16 do
            local detail = turtle.getItemDetail(slot)
            if detail and detail.name == wanted then return slot end
        end
    end
    return nil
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

-- Material chest directly to the turtle's left.
-- Fuel and reserved floor-replacement blocks are never deposited.
function H.depositToLeftChest()
    turtle.turnLeft()

    local exists, block = turtle.inspect()
    local depositedItems = 0

    if exists and block and H.isContainer(block.name) then
        for slot = 1, 16 do
            local detail = turtle.getItemDetail(slot)
            if detail and not H.isFuelItem(detail.name)
                and not H.isFloorBlock(detail.name)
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
                and not H.isFloorBlock(detail.name)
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
    if not block then return false, "UNKNOWN_BLOCK" end

    if H.isPurgeTarget(block.name) then
        local ok, reason = turtle.dig()
        if not ok then
            return false, (block.name or "UNKNOWN_BLOCK") .. ": " .. tostring(reason)
        end

        H.report(queenId, "PURGED_BLOCK", {
            block = block.name,
            surface = "FRONT"
        })

        sleep(C.worker.dig_delay)

        if turtle.detect() then
            return false, block.name .. " remains after digging"
        end

        return true, block.name
    end

    if H.isSoftClearTarget(block.name) then
        local ok, reason = turtle.dig()
        if not ok then
            return false, (block.name or "UNKNOWN_PLANT") .. ": " .. tostring(reason)
        end

        H.report(queenId, "CLEARED_VEGETATION", { block = block.name })
        sleep(C.worker.dig_delay)

        if turtle.detect() then
            return false, block.name .. " remains after clearing"
        end

        -- Return the plant name as a third result; it is not biomass.
        return true, nil, block.name
    end

    return false, block.name
end

-- Replace an infected floor block immediately with a clean block.
-- If no replacement is in inventory, do not dig the floor.
function H.purgeCurrentFloor(queenId)
    local exists, block = turtle.inspectDown()
    if not exists then
        return false, "NO_FLOOR_BLOCK_BELOW"
    end

    if not block or not H.isPurgeTarget(block.name) then
        return true, nil
    end

    local slot = H.findFloorSlot()
    if not slot then
        return false, "NO_CLEAN_FLOOR_REPLACEMENT_BLOCK"
    end

    turtle.select(slot)
    local dug, reason = turtle.digDown()
    if not dug then
        return false, block.name .. ": " .. tostring(reason)
    end

    turtle.select(slot)
    local placed, placeReason = turtle.placeDown()
    if not placed then
        H.report(queenId, "FLOOR_REPLACEMENT_FAILED", {
            block = block.name,
            reason = tostring(placeReason)
        })
        return false, "FLOOR_REPLACEMENT_FAILED: " .. tostring(placeReason)
    end

    H.report(queenId, "PURGED_BLOCK", {
        block = block.name,
        surface = "FLOOR"
    })

    return true, block.name
end

function H.purgeCurrentCeiling(queenId)
    local exists, block = turtle.inspectUp()
    if not exists or not block or not H.isPurgeTarget(block.name) then
        return true, nil
    end

    local ok, reason = turtle.digUp()
    if not ok then
        return false, block.name .. ": " .. tostring(reason)
    end

    H.report(queenId, "PURGED_BLOCK", {
        block = block.name,
        surface = "CEILING"
    })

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
