-- HIVE WORKER
-- Faster expanding patrol with vegetation clearing and automatic inventory-aware docking.

local C = require("hive_config")
local H = require("hive_common")

local queenId = tonumber((...))
local role = "WORKER"

if not queenId then
    printError("Queen ID missing. Start this file through drone.lua.")
    return
end

if not H.openNetwork() then
    printError("No modem available.")
    return
end

local stats = H.loadTable("worker_stats.txt", {
    purged = 0,
    vegetationCleared = 0,
    width = C.worker.width,
    rows = C.worker.rows,
    cycles = 0
})

stats.purged = stats.purged or 0
stats.vegetationCleared = stats.vegetationCleared or 0
stats.width = math.max(C.worker.width, tonumber(stats.width) or C.worker.width)
stats.rows = math.max(C.worker.rows, tonumber(stats.rows) or C.worker.rows)
stats.cycles = stats.cycles or 0

local path = {}
local purgedThisRun = 0
local vegetationThisRun = 0
local nextHeartbeat = 0
local paused = false
local stopRequested = false
local currentTask = "STARTING"

local function showStatus(extra)
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()
    term.setCursorPos(1, 1)

    print("========== HIVE WORKER ==========")
    print("ID: " .. tostring(os.getComputerID()))
    print("Queen: " .. tostring(queenId))
    print("Task: " .. currentTask)
    print("Sector: " .. tostring(stats.width) .. " x " .. tostring(stats.rows))
    print("Purged this run: " .. tostring(purgedThisRun))
    print("Total purged: " .. tostring(stats.purged))
    print("Grass cleared total: " ..
        tostring(stats.vegetationCleared + vegetationThisRun))
    print("Fuel: " .. tostring(turtle.getFuelLevel()))
    print("Salvage slots: " .. tostring(H.countSalvageSlots()))
    if extra then print(extra) end
end

local function heartbeat(task)
    currentTask = task
    if os.clock() >= nextHeartbeat then
        H.sendHeartbeat(queenId, role, task)
        nextHeartbeat = os.clock() + C.heartbeat_interval
    end
end

local function checkCommands()
    local command = H.pollQueen(queenId)
    if command == "STOP" then stopRequested = true end
    if command == "PAUSE" then paused = true end
    if command == "RESUME" then paused = false end
end

local function service(task)
    heartbeat(task)
    checkCommands()

    while paused and not stopRequested do
        heartbeat("PAUSED")
        showStatus("Paused by Queen.")
        checkCommands()
        sleep(1)
    end

    return not stopRequested
end

local function turnLeft()
    turtle.turnLeft()
    path[#path + 1] = "L"
end

local function turnRight()
    turtle.turnRight()
    path[#path + 1] = "R"
end

local function purgeCurrentCell()
    local floorOK, floorBlock = H.purgeCurrentFloor(queenId)
    if not floorOK then return false, floorBlock end
    if floorBlock then purgedThisRun = purgedThisRun + 1 end

    local ceilingOK, ceilingBlock = H.purgeCurrentCeiling(queenId)
    if not ceilingOK then return false, ceilingBlock end
    if ceilingBlock then purgedThisRun = purgedThisRun + 1 end

    return true
end

local function moveForward(row, column, width, rows)
    if not service("PATROL " .. tostring(row) .. "/" .. tostring(rows) ..
        " CELL " .. tostring(column) .. "/" .. tostring(width)) then
        return false, "STOPPED"
    end

    if H.countSalvageSlots() >= C.worker.max_salvage_slots then
        return false, "INVENTORY_NEAR_FULL"
    end

    local fuel = turtle.getFuelLevel()
    if fuel ~= "unlimited" and fuel <= C.worker.reserve_fuel then
        return false, "LOW_FUEL"
    end

    local cellOK, cellReason = purgeCurrentCell()
    if not cellOK then
        H.report(queenId, "WORKER_BLOCKED", { block = cellReason })
        return false, "BLOCKED: " .. tostring(cellReason)
    end

    local clear, clearedBlock, clearedPlant = H.clearFront(queenId)
    if not clear then
        H.report(queenId, "WORKER_BLOCKED", { block = clearedBlock })
        return false, "BLOCKED: " .. tostring(clearedBlock)
    end

    if clearedBlock then
        purgedThisRun = purgedThisRun + 1
    end

    if clearedPlant then
        vegetationThisRun = vegetationThisRun + 1
    end

    local moved, reason = turtle.forward()
    if not moved then
        return false, "MOVE_FAILED: " .. tostring(reason)
    end

    path[#path + 1] = "F"
    showStatus("Patrol row " .. tostring(row) .. ", cell " .. tostring(column))
    return true
end

local function returnHome()
    heartbeat("RETURNING_TO_BASE")
    showStatus("Retracing recorded route.")

    for i = #path, 1, -1 do
        local action = path[i]

        if action == "F" then
            local ok, reason = turtle.back()
            if not ok then
                H.report(queenId, "RETURN_FAILED", { reason = tostring(reason) })
                showStatus("RETURN FAILED: " .. tostring(reason))
                return false
            end
        elseif action == "L" then
            turtle.turnRight()
        elseif action == "R" then
            turtle.turnLeft()
        end
    end

    path = {}
    return true
end

local function requiredFuel(width, rows)
    local outwardMoves = rows * (width - 1) + (rows - 1)
    return math.max(C.worker.minimum_start_fuel,
        outwardMoves * 2 + C.worker.reserve_fuel)
end

local function waitForFuel(target)
    while not stopRequested do
        H.refuelFromInventory(target)
        H.refuelFromRearChest(target)

        local fuel = turtle.getFuelLevel()
        if fuel == "unlimited" or fuel >= target then
            return true
        end

        heartbeat("WAITING_FOR_FUEL")
        H.report(queenId, "NEED_FUEL", { fuel = fuel, required = target })
        showStatus("Waiting for fuel in the rear chest.")
        checkCommands()
        sleep(5)
    end

    return false
end

local function dockAndUnload()
    heartbeat("DOCKING / UNLOADING")
    local deposited, outputStatus = H.depositToLeftChest()

    if outputStatus == "NO_OUTPUT_CHEST" then
        H.report(queenId, "OUTPUT_CHEST_MISSING", {
            itemsDeposited = deposited
        })
    elseif outputStatus == "CHEST_FULL_OR_ITEMS_REMAIN" then
        H.report(queenId, "OUTPUT_CHEST_FULL", {
            itemsDeposited = deposited
        })
    else
        H.report(queenId, "OUTPUT_UNLOADED", {
            itemsDeposited = deposited
        })
    end

    H.refuelFromRearChest(C.worker.minimum_start_fuel)
    showStatus("Docked. Deposited " .. tostring(deposited) ..
        " items. Output: " .. tostring(outputStatus))
end

local function sweepSector(width, rows)
    path = {}
    purgedThisRun = 0
    vegetationThisRun = 0
    local completed = true
    local reason = "SECTOR_COMPLETE"

    heartbeat("EXPANDING_" .. tostring(width) .. "x" .. tostring(rows))
    showStatus("Starting new patrol sector.")

    for row = 1, rows do
        for column = 1, width - 1 do
            local ok, why = moveForward(row, column, width, rows)
            if not ok then
                completed = false
                reason = why
                break
            end
        end

        if not completed then break end

        if row < rows then
            if row % 2 == 1 then
                turnRight()
            else
                turnLeft()
            end

            local ok, why = moveForward(row + 1, 0, width, rows)
            if not ok then
                completed = false
                reason = why
                break
            end

            if row % 2 == 1 then
                turnRight()
            else
                turnLeft()
            end
        end
    end

    if completed then
        local cellOK, cellReason = purgeCurrentCell()
        if not cellOK then
            completed = false
            reason = "BLOCKED: " .. tostring(cellReason)
        end
    end

    local returned = returnHome()

    if returned then
        dockAndUnload()
    else
        H.report(queenId, "WORKER_STRANDED", {})
        showStatus("EMERGENCY: unable to return to base.")
        stopRequested = true
    end

    stats.purged = stats.purged + purgedThisRun
    stats.vegetationCleared = stats.vegetationCleared + vegetationThisRun
    stats.cycles = stats.cycles + 1

    -- Expand after a complete sweep, or after an early inventory return.
    if returned and (completed or reason == "INVENTORY_NEAR_FULL") then
        stats.width = math.min(C.worker.max_width, width + C.worker.growth_step)
        stats.rows = math.min(C.worker.max_rows, rows + C.worker.growth_step)
    end

    H.saveTable("worker_stats.txt", stats)

    H.report(queenId, "WORKER_CYCLE", {
        purgedThisRun = purgedThisRun,
        vegetationCleared = vegetationThisRun,
        totalPurged = stats.purged,
        width = width,
        rows = rows,
        nextWidth = stats.width,
        nextRows = stats.rows,
        completed = completed,
        reason = reason,
        returned = returned
    })

    showStatus("Cycle ended: " .. tostring(reason))
    return returned
end

term.clear()
term.setCursorPos(1, 1)
print("HIVE WORKER ONLINE")
print("Vegetation clearing enabled for approved low plants.")
print("Spore/sculk biomass purge enabled.")
print("Output chest: directly LEFT at the starting dock.")
print("Fuel chest: directly BEHIND the starting dock.")
sleep(2)

while not stopRequested do
    local width = stats.width
    local rows = stats.rows
    local fuelTarget = requiredFuel(width, rows)

    if waitForFuel(fuelTarget) then
        sweepSector(width, rows)
    end

    if not stopRequested then
        heartbeat("DOCKED / WAITING")
        showStatus("Waiting " .. tostring(C.worker.cycle_delay) ..
            "s before next sweep.")
        sleep(C.worker.cycle_delay)
    end
end

H.report(queenId, "GOODBYE", {})
print("HIVE WORKER STOPPED.")
