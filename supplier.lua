-- HIVE SUPPLIER
-- Release 3.0.0: stationary fuel relay.
-- Fuel input chest is in front; fuel output chest is behind.

local C = require("hive_config")
local H = require("hive_common")

local queenId = tonumber((...))
local role = "SUPPLIER"

if not queenId then
    printError("Queen ID missing. Start this file through drone.lua.")
    return
end

if not H.openNetwork() then
    printError("No modem available.")
    return
end

local function safeTick()
    local command = H.processMessages(queenId)
    if command == "STOP" or command == "ROLE_CHANGED" then return false, command end
    if not H.checkQueenLease() then return false, "QUEEN_LINK_LOST" end
    return true
end

local function heartbeat(task)
    H.sendHeartbeat(queenId, role, task)
end

local function checkChests()
    local frontExists, front = turtle.inspect()
    if not frontExists or not front or not H.isContainer(front.name) then
        return false, "FUEL INPUT chest must be directly in front."
    end

    turtle.turnLeft()
    turtle.turnLeft()
    local rearExists, rear = turtle.inspect()
    turtle.turnLeft()
    turtle.turnLeft()

    if not rearExists or not rear or not H.isContainer(rear.name) then
        return false, "FUEL OUTPUT chest must be directly behind."
    end

    return true
end

local function transferFuel()
    local valid, reason = checkChests()
    if not valid then return 0, reason end

    -- The input chest must contain only approved fuel items.
    -- The Supplier never transfers unknown items to the output chest.
    local movedItems = 0

    for _ = 1, 4 do
        local safe = safeTick()
        if not safe then return movedItems, "STOPPED" end

        local empty = H.findEmptySlot()
        if not empty then break end

        turtle.select(empty)
        if not turtle.suck(16) then break end
    end

    turtle.turnLeft()
    turtle.turnLeft()

    local outputExists, output = turtle.inspect()
    if not outputExists or not output or not H.isContainer(output.name) then
        turtle.turnLeft()
        turtle.turnLeft()
        return movedItems, "OUTPUT_CHEST_MISSING"
    end

    local stopped = false
    for slot = 1, 16 do
        local safe = safeTick()
        if not safe then
            stopped = true
            break
        end

        local detail = turtle.getItemDetail(slot)
        if detail and H.isFuelItem(detail.name) then
            local before = turtle.getItemCount(slot)
            turtle.select(slot)
            turtle.drop()
            movedItems = movedItems + (before - turtle.getItemCount(slot))
        end
    end

    local fuelRemaining = 0
    for slot = 1, 16 do
        local detail = turtle.getItemDetail(slot)
        if detail and H.isFuelItem(detail.name) then
            fuelRemaining = fuelRemaining + detail.count
        end
    end

    turtle.turnLeft()
    turtle.turnLeft()

    if stopped then return movedItems, "STOPPED" end
    if fuelRemaining > 0 then return movedItems, "OUTPUT_CHEST_FULL_OR_FUEL_REMAINS" end
    return movedItems, "OK"
end

term.clear()
term.setCursorPos(1, 1)
print("HIVE SUPPLIER 3.0 ONLINE")
print("Input chest: FRONT")
print("Output chest: BEHIND")
print("Only coal, charcoal, coal blocks and blaze rods are relayed.")

while true do
    heartbeat("FUEL_RELAY")

    local safe, command = safeTick()
    if not safe then
        H.report(queenId, "GOODBYE", { role = role, reason = command })
        print("Supplier stopped: " .. tostring(command))
        return
    end

    local moved, status = transferFuel()

    if status ~= "OK" then
        heartbeat("WAITING_FOR_CHESTS")
        print(status)
    elseif moved > 0 then
        H.report(queenId, "SUPPLIER_TRANSFER", { items = moved })
        print("Transferred fuel items: " .. tostring(moved))
    end

    sleep(C.supplier.transfer_interval)
end
