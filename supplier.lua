-- HIVE SUPPLIER
-- Stationary fuel courier: transfers fuel from a source chest to an output chest.
-- It does not move and therefore does not consume turtle fuel.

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

local function heartbeat(task)
    H.sendHeartbeat(queenId, role, task)
end

local function checkSourceAndOutput()
    local frontExists, front = turtle.inspect()
    if not frontExists or not front or not H.isContainer(front.name) then
        return false, "Place a fuel source chest in front of the Supplier."
    end

    turtle.turnLeft()
    turtle.turnLeft()
    local backExists, back = turtle.inspect()
    turtle.turnLeft()
    turtle.turnLeft()

    if not backExists or not back or not H.isContainer(back.name) then
        return false, "Place an output fuel chest behind the Supplier."
    end

    return true
end

term.clear()
term.setCursorPos(1, 1)
print("HIVE SUPPLIER ONLINE")
print("Front chest: fuel input")
print("Rear chest: fuel output")

while true do
    local valid, reason = checkSourceAndOutput()

    if not valid then
        heartbeat("WAITING_FOR_FUEL_CHESTS")
        print(reason)
        sleep(C.supplier.transfer_interval)
    else
        local moved = 0

        -- Collect fuel only. The source chest must contain fuel items only.
        for _ = 1, 4 do
            local empty = H.findEmptySlot()
            if not empty then break end

            turtle.select(empty)
            if not turtle.suck(16) then break end
        end

        -- Turn to output chest and transfer only approved fuel items.
        turtle.turnLeft()
        turtle.turnLeft()

        local outputExists, output = turtle.inspect()
        if outputExists and output and H.isContainer(output.name) then
            for slot = 1, 16 do
                local detail = turtle.getItemDetail(slot)
                if detail and H.isFuelItem(detail.name) then
                    turtle.select(slot)
                    if turtle.drop() then
                        moved = moved + 1
                    end
                end
            end
        end

        turtle.turnLeft()
        turtle.turnLeft()

        heartbeat(moved > 0 and "FUEL_TRANSFERRED" or "WAITING_FOR_FUEL_STOCK")
        if moved > 0 then
            H.report(queenId, "SUPPLIER_TRANSFER", { stacks = moved })
        end

        sleep(C.supplier.transfer_interval)
    end
end
