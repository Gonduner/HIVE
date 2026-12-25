-- HIVE WORKER
-- Expanding bounded patrol. Removes only configured Spore/sculk/mycelium blocks.
-- Replaces infected floor blocks with clean blocks carried in its inventory.
-- Retraces its path, docks, deposits salvage, and refuels from the rear chest.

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
    width = C.worker.width,
    rows = C.worker.rows,
    cycles = 0
})

stats.purged = stats.purged or 0
stats.width = math.max(C.worker.width, tonumber(stats.width) or C.worker.width)
stats.rows = math.max(C.worker.rows, tonumber(stats.rows) or C.worker.rows)
stats.cycles = stats.cycles or 0

local path = {}
local purgedThisRun = 0
local nextHeartbeat = 0
local paused = false
local stopRequested = false

local function heartbeat(task)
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

local function moveForward()
    if not service("PURGING") then return false, "STOPPED" end

    local fuel = turtle.getFuelLevel()
    if fuel ~= "unlimited" and fuel <= C.worker.reserve_fuel then
        return false, "LOW_FUEL"
    end

    local cellOK, cellReason = purgeCurrentCell()
    if not cellOK then
        H.report(queenId, "WORKER_BLOCKED", { block = cellReason })
        return false, "BLOCKED: " .. tostring(cellReason)
    end

    local clear, clearedBlock = H.clearFront(queenId)
    if not clear then
        H.report(queenId, "WORKER_BLOCKED", { block = clearedBlock })
        return false, "BLOCKED: " .. tostring(clearedBlock)
    end

    if clearedBlock then purgedThisRun = purgedThisRun + 1 end

    local ok, reason = turtle.forward()
    if not ok then
        return false, "MOVE_FAILED: " .. tostring(reason)
    end

    path[#path + 1] = "F"
    return true
end

local function returnHome()
    H.sendHeartbeat(queenId, role, "RETURNING_TO_BASE")

    for i = #path, 1, -1 do
        local action = path[i]

        if action == "F" then
            local ok, reason = turtle.back()
            if not ok then
                H.report(queenId, "RETURN_FAILED", { reason = tostring(reason) })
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

        H.sendHeartbeat(queenId, role, "WAITING_FOR_FUEL")
        H.report(queenId, "NEED_FUEL", { fuel = fuel, required = target })
        checkCommands()
        sleep(5)
    end

    return false
end

local function sweepSector(width, rows)
    path = {}
    purgedThisRun = 0
    local completed = true
    local reason = "SECTOR_COMPLETE"

    H.sendHeartbeat(queenId, role, "EXPANDING_" .. width .. "x" .. rows)

    for row = 1, rows do
        for column = 1, width - 1 do
            local ok, why = moveForward()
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

            local ok, why = moveForward()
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

    -- Clean the final tile before leaving the sector.
    if completed then
        local cellOK, cellReason = purgeCurrentCell()
        if not cellOK then
            completed = false
            reason = "BLOCKED: " .. tostring(cellReason)
        end
    end

    local returned = returnHome()

    if returned then
        H.depositToLeftChest()
        H.refuelFromRearChest(C.worker.minimum_start_fuel)
    else
        H.report(queenId, "WORKER_STRANDED", {})
        stopRequested = true
    end

    stats.purged = stats.purged + purgedThisRun
    stats.cycles = stats.cycles + 1

    if completed and returned then
        stats.width = math.min(C.worker.max_width, width + C.worker.growth_step)
        stats.rows = math.min(C.worker.max_rows, rows + C.worker.growth_step)
    end

    H.saveTable("worker_stats.txt", stats)

    H.report(queenId, "WORKER_CYCLE", {
        purgedThisRun = purgedThisRun,
        totalPurged = stats.purged,
        width = width,
        rows = rows,
        nextWidth = stats.width,
        nextRows = stats.rows,
        completed = completed,
        reason = reason,
        returned = returned
    })

    return returned
end

term.clear()
term.setCursorPos(1, 1)
print("HIVE WORKER ONLINE")
print("Initial sector: " .. C.worker.width .. " x " .. C.worker.rows)
print("Growth limit: " .. C.worker.max_width .. " x " .. C.worker.max_rows)
print("Removes configured Spore/sculk targets at front, floor, and ceiling.")
print("Floor targets are replaced with clean blocks from turtle inventory.")
print("Unknown blocks and ordinary terrain are protected.")

while not stopRequested do
    local width = stats.width
    local rows = stats.rows
    local fuelTarget = requiredFuel(width, rows)

    if waitForFuel(fuelTarget) then
        sweepSector(width, rows)
    end

    if not stopRequested then
        H.sendHeartbeat(queenId, role, "DOCKED / WAITING")
        sleep(C.worker.cycle_delay)
    end
end

H.report(queenId, "GOODBYE", {})
print("HIVE WORKER STOPPED.")
